function trace=regenerate_satmo(factory,destination)
% Provide a constructor for the external SATMO app, e.g. @SATMO.
% SPDX-FileCopyrightText: 2026 LEO GNSS Thermal Simulator contributors
% SPDX-License-Identifier: MIT
assert(~isfile(destination),'Choose a new CSV path.');
nodeNames={'Zenith','Nadir','Forward','Aft','North','South','Internal'};
durationS=6000; timeStepS=1; betaDeg=90;
app=factory();
cleanup = onCleanup(@() delete(app)); %#ok<NASGU>
app.SATMOUIFigure.Visible = 'off';
app.AnalysisModeButtonGroup.SelectedObject = app.GenericButton;
app.InitialBetaAngleDegEditField.Value = betaDeg - 1;
app.FinalBetaAngleDegEditField.Value = betaDeg;
app.IncrementBetaAngleDegEditField.Value = 1;
app.OrbitAltitudeKmEditField.Value = 400;
app.SimulationDurationSEditField.Value = durationS;
app.TimeStepSSpinner.Value = timeStepS;

earthRadiusKm = app.PrimaryBodyRadiusKmEditField.Value;
earthMassKg = app.PrimaryBodyMassKgEditField.Value;
G = 6.6743e-11;
app.SatelliteOrbitalPeriod_s.Value = 2*pi*sqrt( ...
    (((earthRadiusKm + app.OrbitAltitudeKmEditField.Value)*1000)^3) / ...
    (G*earthMassKg));
app.CriticalBetaAngle_deg.Value = asind(earthRadiusKm / ...
    (earthRadiusKm + app.OrbitAltitudeKmEditField.Value));

app.SolarFluxHotWm2EditField.Value = 1361;
app.SolarFluxColdWm2EditField.Value = 1361;
app.AlbedoHotEditField.Value = 0;
app.AlbedoColdEditField.Value = 0;
app.SunSideIRPlanetshineHotWm2EditField.Value = 0;
app.SunSideIRPlanetshineColdWm2EditField.Value = 0;
app.DarkSideIRPlanetshineHotWm2EditField.Value = 0;
app.DarkSideIRPlanetshineColdWm2EditField.Value = 0;

for k = 1:numel(nodeNames)
    node = nodeNames{k};
    app.(['FaceMasskgEditField_' node]).Value = 0.25;
    app.(['SpecificHeatJpkgKEditField_' node]).Value = 896;
    app.(['InitialTemperatureHotCEditField_' node]).Value = 20;
    app.(['InitialTemperatureColdCEditField_' node]).Value = 20;
    app.(['InternalHeatLoadSunlightWEditField_' node]).Value = double(k <= 6) * 0.5;
    app.(['InternalHeatLoadShadowWEditField_' node]).Value = double(k <= 6) * 0.5;
    app.(['HeaterPowerEditField_' node]).Value = 0;
    if k <= 6
        app.(['Aream2EditField_' node]).Value = 0.01;
        app.(['AbsorptivityEffectiveHotEditField_' node]).Value = 1;
        app.(['AbsorptivityEffectiveColdEditField_' node]).Value = 1;
        app.(['EmissivityEffectiveHotEditField_' node]).Value = 1;
        app.(['EmissivityEffectiveColdEditField_' node]).Value = 1;
    end
end

conductance = zeros(7);
opposites = [1 2; 3 4; 5 6];
for i = 1:6
    for j = i+1:6
        if ~any(all(sort([i j]) == opposites, 2))
            conductance(i,j) = 0.12;
            conductance(j,i) = 0.12;
        end
    end
end
app.ContactConductanceUITable.Data = conductance;

callback = app.RunSATMOButton.ButtonPushedFcn;
feval(callback, app.RunSATMOButton, []);

axesHandles = findall(app.PlotPanel_Temperatures, 'Type', 'axes');
timeS = [];
temperatureK = nan(durationS/timeStepS + 1, numel(nodeNames));
for k = 1:numel(nodeNames)
    expectedTitle = [nodeNames{k} ' (Hot)'];
    index = find(arrayfun(@(ax) strcmp(ax.Title.String, expectedTitle), axesHandles), 1);
    assert(~isempty(index), 'Missing SATMO axis: %s', expectedTitle);
    contourObject = axesHandles(index).Children(1);
    row = contourObject.YData == betaDeg;
    assert(nnz(row) == 1, 'SATMO beta row was not unique.');
    timeS = contourObject.XData(:);
    temperatureK(:, k) = contourObject.ZData(row, :)' + 273.15;
end

assert(isequal(timeS,(0:6000)') && all(isfinite(temperatureK(:))));
trace=table(timeS,'VariableNames',{'time_s'});
for k=1:7
    trace.(['satmo_' lower(nodeNames{k}) '_k'])=temperatureK(:,k);
end
writetable(trace,destination);
end
