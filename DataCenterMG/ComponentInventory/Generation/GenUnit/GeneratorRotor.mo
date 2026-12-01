within DataCenterMG.ComponentInventory.Generation.GenUnit;
model GeneratorRotor
  "Generator rotor as ONE inertia with two shaft ends (turbine side, exciter side) and the swing equation"
  extends BaseClasses.PartialGeneratorRotor;
  Modelica.Mechanics.Rotational.Components.Inertia rotor(J=J) "Whole generator rotor (2H on M_b)"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  Modelica.Mechanics.Rotational.Sources.Torque electrical(useSupport=false)
    "Electrical (air-gap) torque Te: the stator field pulls against the rotation"
    annotation (Placement(transformation(extent={{-80,-50},{-60,-30}})));
  Modelica.Mechanics.Rotational.Sources.Torque damping(useSupport=false)
    "Speed damping D, opposes the speed deviation"
    annotation (Placement(transformation(extent={{20,-50},{40,-30}})));
initial equation
  if steadyStateInit then
    rotor.phi = ANGLE0*2/pole_no "Start at the machine's power-flow angle";
    rotor.w = 0 "Start at synchronous speed";
  end if;
equation
  // Swing equation (torque form), assembled by the connections below:
  //   J*der(w) = tau(flange_a) + tau(flange_b) - (Te + Tdamp)*Tb
  electrical.tau = -TELEC*Tb;
  damping.tau = -Tdamp*Tb;
  SPEED = rotor.w/wm;
  ANGLE = rotor.phi*pole_no/2;
  PHI = {ANGLE, ANGLE};
  T_gen = 0;
  connect(flange_a, rotor.flange_a) annotation (Line(points={{-100,0},{-10,0}}));
  connect(rotor.flange_b, flange_b) annotation (Line(points={{10,0},{100,0}}));
  connect(electrical.flange, rotor.flange_a) annotation (Line(points={{-60,-40},
          {-40,-40},{-40,0},{-10,0}}));
  connect(damping.flange, rotor.flange_b) annotation (Line(points={{40,-40},{60,
          -40},{60,0},{10,0}}));
  annotation (Icon(graphics={Rectangle(extent={{-50,50},{50,-50}}, lineColor={0,0,0}, fillColor={0,90,180}, fillPattern=FillPattern.Solid),
        Text(extent={{-90,-60},{90,-90}}, textString="2H = %H")}),
    Documentation(info="<html>
<p>The generator rotor is <b>one mass</b> with two shaft ends: the turbine shaft connects to <code>flange_a</code>, the exciter shaft to <code>flange_b</code>. Three torques act on it:</p>
<ul>
<li>the <b>turbine-side shaft torque</b>, through flange_a (mechanical, N&middot;m);</li>
<li>the <b>exciter-side shaft torque</b>, through flange_b (mechanical, N&middot;m);</li>
<li>the <b>electrical torque Te</b> (input TELEC, pu), plus speed damping D. These do not come through a shaft: the stator field acts directly on the rotor body, so they are applied to the inertia by the torque sources <code>electrical</code> and <code>damping</code>.</li>
</ul>
<pre>J dw/dt = tau(flange_a) + tau(flange_b) - (Te + D*w/(1+w))*Tb,     J = 2H*M_b/wm^2</pre>
<p>With the exciter mass removed this is exactly the OpenIPSL swing equation <code>2H dw/dt = (PMECH - D w)/(1+w) - Te</code> with PMECH = Tshaft&middot;(1+w).</p>
<p>Outputs: SPEED = w/wm (pu deviation) and ANGLE (electrical rad) go to <code>GENDCOTorqueCoupling</code>. See <code>BaseClasses.PartialGeneratorRotor</code> for the reference frame.</p>
<p>This is the reference model for <code>GeneratorRotorSplit</code>: with a very large Ksplit the split rotor must give the same answer (<code>Tests.GeneratorRotor.SingleVsSplit</code>). Stand-alone check: <code>Tests.GeneratorRotor.TorqueStep</code>.</p></html>"),
    Diagram(graphics={Text(extent={{-90,90},{90,60}}, textColor={0,0,0},
          textString="J dw/dt = tau(flange_a) + tau(flange_b) - (Te + Tdamp)*Tb"),
        Line(
          points={{-84,-40},{-90,-40},{-90,-80},{-40,-80},{-40,-100}},
          color={0,0,255},
          pattern=LinePattern.Dash),
        Line(
          points={{16,-40},{10,-40},{10,-80},{40,-80},{40,-100}},
          color={0,0,255},
          pattern=LinePattern.Dash)}));
end GeneratorRotor;
