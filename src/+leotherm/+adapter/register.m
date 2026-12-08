function adapter = register(adapter)
%REGISTER Register a user-supplied adapter descriptor.
adapter = leotherm.adapter.registry('register', adapter);
end

% SPDX-FileCopyrightText: 2026 LEO GNSS Thermal Simulator contributors
% SPDX-License-Identifier: MIT
