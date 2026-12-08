function root = installRoot
%INSTALLROOT Locate bundled resources in MATLAB or a compiled application.
root = fileparts(fileparts(fileparts(mfilename('fullpath'))));
end

% SPDX-FileCopyrightText: 2026 LEO GNSS Thermal Simulator contributors
% SPDX-License-Identifier: MIT
