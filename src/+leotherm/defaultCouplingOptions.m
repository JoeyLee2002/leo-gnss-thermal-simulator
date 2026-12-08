function options = defaultCouplingOptions
%DEFAULTCOUPLINGOPTIONS Return explicit, disabled coupling-boundary settings.
options = struct('contacts', struct([]), 'volumeThermal', struct( ...
    'initialTemperatureK', 293.15, 'fixedNodeIndices', [], ...
    'fixedTemperatureK', 293.15, 'maximumTemperatureK', 500));
end

% SPDX-FileCopyrightText: 2026 LEO GNSS Thermal Simulator contributors
% SPDX-License-Identifier: MIT
