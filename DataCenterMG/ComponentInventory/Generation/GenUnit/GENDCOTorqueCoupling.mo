within DataCenterMG.ComponentInventory.Generation.GenUnit;
model GENDCOTorqueCoupling
  "GENDCO without the swing equation: rotor speed and angle come from the mechanical side (GeneratorRotor / GeneratorRotorSplit)"
  extends BaseClasses.GENDCO_Base;
  Modelica.Blocks.Interfaces.RealInput SPEED_IN "Rotor speed deviation, pu (from the generator inertia)"
    annotation (Placement(transformation(extent={{-140,40},{-100,80}}), iconTransformation(extent={{-140,40},{-100,80}})));
  Modelica.Blocks.Interfaces.RealInput ANGLE_IN "Rotor angle, electrical rad (from the generator inertia)"
    annotation (Placement(transformation(extent={{-140,0},{-100,40}}), iconTransformation(extent={{-140,0},{-100,40}})));
equation
  w = SPEED_IN;
  delta = ANGLE_IN;
  annotation (Icon(graphics={Text(extent={{-96,70},{-40,50}}, textColor={0,0,255}, textString="SPEED_IN"),
        Text(extent={{-96,30},{-40,10}}, textColor={0,0,255}, textString="ANGLE_IN"),
        Text(extent={{-96,-80},{-50,-100}}, textColor={0,0,255}, textString="TELEC"),
        Text(extent={{-96,100},{-50,80}}, textColor={0,0,255}, textString="ANGLE0"),
        Text(extent={{-60,20},{60,-20}}, textColor={0,0,255}, textString="GENDCO-T")}),
    Documentation(info="<html><p>Same electrical equations as <code>GENDCO</code> (shared <code>BaseClasses.GENDCO_Base</code>), but the swing equation is removed.
The generator inertia and the swing equation live in <code>GeneratorRotor</code> (or <code>GeneratorRotorSplit</code>), which has two shaft ends (turbine side and exciter side).</p>
<pre>TELEC  -> generator.TELEC     (air-gap torque, pu)
ANGLE0 -> generator.ANGLE0    (initial rotor angle, rad)
generator.SPEED -> SPEED_IN   generator.ANGLE -> ANGLE_IN</pre>
<p>H and D of this model are not used here: give them to the generator rotor (GenUnitTcoupling does this for you).</p></html>"));
end GENDCOTorqueCoupling;
