within DataCenterMG.ComponentInventory.Generation.GenUnit;
model GeneratorShaftCoupling
  "Ties a rotational flange to an OpenIPSL machine: flange angle follows the rotor angle, flange torque becomes PMECH"
  import SI = Modelica.Units.SI;
  outer OpenIPSL.Electrical.SystemBase SysData;
  parameter OpenIPSL.Types.ApparentPower M_b "Machine base power, same as the generator's M_b";
  parameter Real pole_no = 2 "Number of poles";
  final parameter SI.AngularVelocity wm = 2*Modelica.Constants.pi*SysData.fn*2/pole_no;
  final parameter SI.Torque Tb = M_b/wm "Base torque";
  Modelica.Blocks.Interfaces.RealInput SPEED "Machine speed deviation, pu (from the machine)"
    annotation (Placement(transformation(extent={{-140,20},{-100,60}})));
  Modelica.Blocks.Interfaces.RealInput ANGLE "Machine rotor angle, electrical rad (from the machine)"
    annotation (Placement(transformation(extent={{-140,-60},{-100,-20}})));
  Modelica.Blocks.Interfaces.RealOutput PMECH "Net shaft power into the generator mass, pu on M_b (to the machine)"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));
  Modelica.Blocks.Interfaces.RealOutput Tshaft "Net shaft torque on the generator, pu"
    annotation (Placement(transformation(extent={{100,-70},{120,-50}})));
  Modelica.Mechanics.Rotational.Interfaces.Flange_a flange "Connect both shaft sides here"
    annotation (Placement(transformation(extent={{-10,90},{10,110}})));
equation
  flange.phi = ANGLE*2/pole_no "rotor angle relative to the synchronous frame, mechanical rad";
  Tshaft = flange.tau/Tb;
  // OpenIPSL swing equation takes power: der(w) = ((PMECH - D*w)/(w + 1) - Te)/(2H)
  PMECH = Tshaft*(1 + SPEED);
  annotation (Icon(graphics={Rectangle(extent={{-100,100},{100,-100}}, lineColor={0,0,0}, fillColor={255,255,255}, fillPattern=FillPattern.Solid),
        Text(extent={{-42,0},{40,-60}},
          textColor={0,0,0},
          textString="shaft
-> 
PMECH"),Text(extent={{-150,100},{150,60}},  textString="%name", textColor={0,0,255})}),
    Documentation(info="<html>
<p>Forces the shaft&rsquo;s generator end to follow the machine&rsquo;s ANGLE. It measures the torque arriving there and sends it to the machine as PMECH.</p>
<p>The generator inertia stays in the OpenIPSL machine; this block makes the shaft flange move with the rotor (angle relative to the synchronous frame) and returns the shaft torque as PMECH.</p>
<p>Verified by <code>Tests.Coupling</code>.</p>
</html>"));
end GeneratorShaftCoupling;
