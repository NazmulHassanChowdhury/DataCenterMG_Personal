within DataCenterMG.ComponentInventory.Generation.Examples;
model GenUnitTcoupling_Case1T_SplitRotor
  "As GenUnitTcoupling_Case1T_GENDCO_IEEET1, but the generator rotor is two halves joined by a spring: turbine and exciter act on different ends"
  extends GenUnitTcoupling_Case1T_GENDCO_IEEET1(unit(shaft(redeclare GenUnit.GeneratorRotorSplit generator(alpha=0.5, Ksplit=Ksplit, Dsplit=Dsplit))));
  parameter Real Ksplit = 200 "Rotor-body stiffness, pu torque per electrical rad (illustrative; no FBM data)";
  parameter Real Dsplit = 0.05 "Rotor-body damping, pu (with 0 the rotor-body mode is very slightly unstable through the air-gap torque)";
  annotation (experiment(StopTime=3, Interval=0.0002, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Same case, with the generator rotor modeled as two masses (0.5&middot;Hgen each) joined by Ksplit. The turbine shaft acts on one half and the exciter on the other; the air-gap torque is shared equally.
This is the configuration the one-ended PMECH coupling (<code>GenUnit</code>) cannot represent.</p>
<p>Compare with <code>GenUnitTcoupling_Case1T_GENDCO_IEEET1</code> (one-inertia <code>GeneratorRotor</code>) and vary Ksplit: a new rotor-body mode appears and the torsional modes and peak shaft torques shift. As Ksplit grows the results approach the rigid case.
<code>unit.shaft.T_gen</code> is the torque inside the rotor body. The stand-alone version of this comparison is <code>GenUnit.Tests.GeneratorRotor.SingleVsSplit</code>.</p>
<p><b>Expected (OpenModelica, Ksplit = 200, Dsplit = 0.05):</b> modes 1.91, 15.64, 20.18, 25.37, 31.48, 47.45, 59.77 Hz and a rotor-body mode at 69.84 Hz (&sigma; = &minus;0.047); peak HP&ndash;IP / IP&ndash;LPA / LPA&ndash;LPB / LPB&ndash;GEN / GEN&ndash;EXC = 0.47 / 0.84 / 1.29 / 1.80 / 0.093 pu (rigid: 0.47 / 0.79 / 1.46 / 2.01 / 0.088); T_gen starts at 0.45 pu. With Dsplit = 0 the 69.84 Hz mode has &sigma; = +0.01 1/s.</p></html>"));
end GenUnitTcoupling_Case1T_SplitRotor;
