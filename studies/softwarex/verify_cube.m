function results=verify_cube
% Unit cube, zero source, fixed 300 K faces, diffusivity 0.001 m^2/s.
% SPDX-FileCopyrightText: 2026 LEO GNSS Thermal Simulator contributors
% SPDX-License-Identifier: MIT
rows=zeros(3,5);
for j=1:3
    n=2^(j+1);
    [x,y,z]=ndgrid(0:n);
    mesh.nodesM=[x(:),y(:),z(:)]/n;
    base=find(x<n & y<n & z<n);
    offsets=perms([1,n+1,(n+1)^2]);
    cells=cell(6,1);
    for k=1:6
        cells{k}=base+[0 cumsum(offsets(k,:))];
    end
    mesh.tetrahedra=vertcat(cells{:});
    model=leotherm.assembleVolumeThermalModel(mesh,struct('densityKgM3',1000,...
        'specificHeatJkgK',100,'conductivityWmK',100));
    mode=10*prod(sin(pi*mesh.nodesM),2);
    bc=struct('fixedNodeIndices',find(any(mesh.nodesM==0 | mesh.nodesM==1,2)),...
        'fixedTemperatureK',300,'theta',0.5,'initialTemperatureK',300+mode);
    exact=300+mode*exp(-3*pi^2*0.001*20);
    final=zeros(numel(x),2);
    for r=1:2
        t=(0:0.5/r:20)';
        T=leotherm.solveVolumeThermal(t,zeros(numel(t),numel(x)),model,bc);
        final(:,r)=T(end,:)';
    end
    e=final(:,2)-exact;
    rows(j,:)=[n,size(mesh.tetrahedra,1),sqrt(mean(e.^2)),max(abs(e)),max(abs(diff(final,1,2)))];
end
assert(all(all(diff(rows(:,3:4))<0)) && rows(end,4)<0.03);
results=array2table(rows,'VariableNames',{'n','elements','nodal_rms_K','max_K','step_change_K'});
end
