function errors=verify_network
% SPDX-FileCopyrightText: 2026 LEO GNSS Thermal Simulator contributors
% SPDX-License-Identifier: MIT
net=twoNodeNetwork;
net.initialTemperatureK=[280;320]; net.capacityJK=[100;200];
net.conductanceWK=[0 1;1 0];
t=(0:2:5000)';
lim=struct('minimumTemperatureK',1,'maximumTemperatureK',1000);
T=leotherm.solveThermalNetwork(t,zeros(numel(t),2),net,baseEnvironment,lim);
eq=(280+2*320)/3;
transient=max(abs(T-(eq+exp(-0.015*t)*([280 320]-eq))),[],'all');
net=oneNodeNetwork;
net.initialTemperatureK=300; net.internalPowerW=50;
net.radiatingAreaM2=1; net.irEmissivity=0.8;
t=(0:10:50000)';
T=leotherm.solveThermalNetwork(t,zeros(size(t)),net,baseEnvironment,lim);
c=leotherm.constants;
equilibrium=abs(T(end)-(50/(0.8*c.sigma)+3^4)^0.25);
errors=table(transient,equilibrium);
assert(transient<1e-5 && equilibrium<0.02);
end

function network = oneNodeNetwork
network.name = 'one_node_test';
network.nodeNames = {'node'};
network.capacityJK = 100;
network.initialTemperatureK = 293;
network.internalPowerW = 0;
network.projectedAreaM2 = 0;
network.radiatingAreaM2 = 0;
network.normalBody = [0, 0, 0];
network.solarAbsorptivity = 0;
network.irEmissivity = 0;
network.conductanceWK = 0;
network.bias.linearMPerK = 0;
network.bias.quadraticNode = 1;
network.bias.quadraticMPerK2 = 0;
end

function network = twoNodeNetwork
one = oneNodeNetwork;
network = one;
network.name = 'two_node_test';
network.nodeNames = {'left', 'right'};
fields = {'capacityJK', 'initialTemperatureK', 'internalPowerW', ...
    'projectedAreaM2', 'radiatingAreaM2', 'solarAbsorptivity', 'irEmissivity'};
for k = 1:numel(fields)
    network.(fields{k}) = repmat(one.(fields{k}), 2, 1);
end
network.normalBody = zeros(2, 3);
network.conductanceWK = zeros(2);
network.bias.linearMPerK = zeros(2, 1);
end

function environment = baseEnvironment
environment.deepSpaceK = 3;
end
