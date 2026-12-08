function diagnostics=phase_diagnostics(folder)
% SPDX-FileCopyrightText: 2026 LEO GNSS Thermal Simulator contributors
% SPDX-License-Identifier: MIT
rows=zeros(36,6);
for k=1:36
    f=dir(fullfile(folder,sprintf('case_%02d_*.mat',k)));
    f=f(~endsWith({f.name},'_refined.mat'));
    assert(isscalar(f),'Expected one standard-grid case per ID.');
    a=load(fullfile(folder,f.name),'result','row','protocolId','sourceFingerprint');
    if k==1, fp=a.sourceFingerprint; end
    assert(strcmp(fp,a.sourceFingerprint) && strcmp(a.result.loads.earthIRModel,'finite_disk'));
    m=a.result.metrics;
    rows(k,:)=[k m.orbitalForcingAmplitudeW m.orbitalResponseAmplitudeK ...
        m.orbitalForcingFitRmseW m.orbitalResponseFitRmseK m.orbitalPhaseHalfWindowDifferenceS];
end
diagnostics=array2table(rows,'VariableNames',{'case_id','forcing_W','response_K',...
    'fit_W','fit_K','half_difference_s'});
end
