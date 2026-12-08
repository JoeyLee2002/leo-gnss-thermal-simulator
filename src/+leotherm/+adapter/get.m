function adapter = get(id)
%GET Return one adapter by id.
adapter = leotherm.adapter.registry('get', id);
end

% SPDX-FileCopyrightText: 2026 LEO GNSS Thermal Simulator contributors
% SPDX-License-Identifier: MIT
