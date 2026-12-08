function stats=verify_resolution(out)
% Compare nested samples, independently initialized and with shared initial state.
% SPDX-FileCopyrightText: 2026 LEO GNSS Thermal Simulator contributors
% SPDX-License-Identifier: MIT
p=sweep36_protocol;
if ~isfolder(out), mkdir(out); end
rows=[];
for id=[2 20 36]
    [ig,ib,ih]=ind2sub([3 4 3],id);
    for n=[360 720 1440]
        [s,net]=sweep36_case(p,p.altitudeKm(ih),p.betaDeg(ib),p.conductanceWK(ig),n);
        current=leotherm.simulateScenario(s,net);
        assert(current.convergence.converged);
        if n>360
            idx=1:2:numel(current.timeS);
            assert(max(abs(current.timeS(idx)-prev.timeS))<1e-7);
            D=abs(current.temperatureK(idx,:)-prev.temperatureK);
            [peak,k]=max(D(:));
            [i,node]=ind2sub(size(D),k);
            t=prev.timeS(i);
            v=current.loads.visibleFraction;
            edges=find(diff(v>=0.5)~=0);
            left=NaN; right=NaN;
            if ~isempty(edges)
                [~,nearest]=min(abs(current.timeS(edges)+s.timeStepS/2-t));
                left=current.timeS(edges(nearest)); right=current.timeS(edges(nearest)+1);
            end
            net.initialTemperatureK=prev.initialTemperatureUsedK;
            replay=@(opts) leotherm.solveThermalNetwork(current.timeS,current.loads.totalExternalW,net,s.environment,opts);
            common=replay(s.integration);
            opts=s.integration; opts.absoluteToleranceK=1e-9; opts.relativeTolerance=1e-11;
            strict=replay(opts);
            rows(end+1,:)=[id n/2 n peak node t left right ...
                abs(prev.metrics.rfTemperatureSpanK-current.metrics.rfTemperatureSpanK) ...
                abs(prev.metrics.orbitalPhaseDelayS-current.metrics.orbitalPhaseDelayS) ...
                max(abs(prev.temperatureK-common(idx,:)),[],'all') ...
                max(abs(current.temperatureK-common),[],'all') ...
                max(abs(strict-common),[],'all')]; %#ok<AGROW>
        end
        prev=current;
        fprintf('Completed %d at %d intervals per orbit\n',id,n);
    end
end
stats=array2table(rows,'VariableNames',{'case_id','coarse','fine','max_K','node','time_s',...
    'nearest_half_light_left_s','nearest_half_light_right_s','span_K','delay_s',...
    'common_start_grid_K','initialization_K','solver_K'});
writetable(stats,fullfile(out,'resolution.csv'));
end
