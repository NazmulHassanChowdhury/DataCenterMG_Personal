within DataCenterMG.ComponentInventory.Generation.GenUnit;
model GeneratorShaftCouplingTorqueCoupling
  "Generator rotor inertia with two shaft ends (turbine side, exciter side) and the swing equation; air-gap torque from GENDCOTorqueCoupling"
  import SI = Modelica.Units.SI;
  outer OpenIPSL.Electrical.SystemBase SysData;
  parameter OpenIPSL.Types.ApparentPower M_b "Machine base power, same as the generator's M_b";
  parameter Real pole_no = 2 "Number of poles";
  parameter OpenIPSL.Types.Time H "Generator rotor inertia constant on M_b, s";
  parameter Real D = 0 "Speed damping, pu (same meaning as OpenIPSL machine D)";
  parameter Boolean splitRotor = false
    "Model the generator rotor as two halves joined by a spring (true) or as one rigid inertia (false)"
    annotation (Evaluate=true, choices(checkBox=true), Dialog(group="Rotor split"));
  parameter Real alpha = 0.5 "Share of H on the turbine-side half (and of the air-gap torque applied there)"
    annotation (Dialog(group="Rotor split", enable=splitRotor));
  parameter Real Ksplit = 200 "Stiffness between the two rotor halves, pu torque per electrical rad"
    annotation (Dialog(group="Rotor split", enable=splitRotor));
  parameter Real Dsplit = 0 "Damping between the two rotor halves, pu torque per pu speed"
    annotation (Dialog(group="Rotor split", enable=splitRotor));
  final parameter SI.AngularVelocity wm = 2*Modelica.Constants.pi*SysData.fn*2/pole_no "Mechanical base speed";
  final parameter SI.Torque Tb = M_b/wm "Base torque";
  final parameter SI.Inertia J = 2*H*M_b/wm^2 "Total rotor inertia";
  Modelica.Mechanics.Rotational.Interfaces.Flange_a flange_a "Turbine side of the generator rotor"
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}})));
  Modelica.Mechanics.Rotational.Interfaces.Flange_b flange_b "Exciter side of the generator rotor"
    annotation (Placement(transformation(extent={{90,-10},{110,10}})));
  Modelica.Blocks.Interfaces.RealInput TELEC "Air-gap torque, pu on M_b (from GENDCOTorqueCoupling.TELEC)"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}}, rotation=90, origin={-40,-120})));
  Modelica.Blocks.Interfaces.RealInput ANGLE0 "Initial rotor angle, rad (from GENDCOTorqueCoupling.ANGLE0)"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}}, rotation=90, origin={40,-120})));
  Modelica.Blocks.Interfaces.RealOutput SPEED "Rotor speed deviation, pu (to the machine and the governor)"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={-40,110})));
  Modelica.Blocks.Interfaces.RealOutput ANGLE "Rotor angle, electrical rad (to the machine)"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={40,110})));
  Modelica.Blocks.Interfaces.RealOutput T_gen "Torque between the two rotor halves, pu (0 for a rigid rotor)"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={80,110})));
  Modelica.Blocks.Interfaces.RealOutput PHI[2] "Angles of the turbine-side and exciter-side rotor halves, electrical rad"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={0,110})));
  Modelica.Mechanics.Rotational.Components.Inertia genT(J=alpha*J) "Turbine-side part of the rotor"
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  Modelica.Mechanics.Rotational.Components.Inertia genE(J=(1 - alpha)*J) "Exciter-side part of the rotor"
    annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  Modelica.Mechanics.Rotational.Components.SpringDamper split(
    c=Ksplit*Tb*pole_no/2, d=Dsplit*Tb/wm, stateSelect=StateSelect.prefer) if splitRotor
    "Rotor body between the two halves"
    annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  Modelica.Mechanics.Rotational.Sources.Torque airGapT(useSupport=false) "Air-gap torque on the turbine-side half"
    annotation (Placement(transformation(extent={{-80,-50},{-60,-30}})));
  Modelica.Mechanics.Rotational.Sources.Torque airGapE(useSupport=false) "Air-gap torque on the exciter-side half"
    annotation (Placement(transformation(extent={{20,-50},{40,-30}})));
  Modelica.Mechanics.Rotational.Sensors.TorqueSensor splitTorque if splitRotor
    annotation (Placement(transformation(extent={{-30,20},{-10,40}})));
  Modelica.Blocks.Sources.Constant zero(k=0) if not splitRotor
    annotation (Placement(transformation(extent={{50,60},{70,80}})));
  Modelica.Blocks.Math.Gain toPu(k=1/Tb) if splitRotor
    annotation (Placement(transformation(extent={{0,60},{20,80}})));
protected
  Real Tel "Air-gap torque including speed damping, pu";
initial equation
  alpha*genT.phi + (1 - alpha)*genE.phi = ANGLE0*2/pole_no "Rotor (centre of mass) starts at the machine's initial angle";
  genT.w = 0;
  if splitRotor then
    der(genT.w) = der(genE.w) "Both halves start with the same acceleration (steady twist)";
    genE.w = genT.w;
  end if;
equation
  // Swing equation in torque form: J*der(w) = shaft torques - (Te + D*w/(1+w))*Tb.
  // With PMECH = Tshaft*(1 + w) this is the OpenIPSL machine swing equation, term for term.
  Tel = TELEC + D*SPEED/(1 + SPEED);
  airGapT.tau = -alpha*Tel*Tb;
  airGapE.tau = -(1 - alpha)*Tel*Tb;
  SPEED = (alpha*genT.w + (1 - alpha)*genE.w)/wm;
  ANGLE = (alpha*genT.phi + (1 - alpha)*genE.phi)*pole_no/2;
  PHI = {genT.phi, genE.phi}*pole_no/2;
  connect(flange_a, genT.flange_a) annotation (Line(points={{-100,0},{-60,0}}));
  connect(genE.flange_b, flange_b) annotation (Line(points={{60,0},{100,0}}));
  connect(airGapT.flange, genT.flange_a) annotation (Line(points={{-60,-40},{-60,0}}));
  connect(airGapE.flange, genE.flange_a) annotation (Line(points={{40,-40},{40,0}}));
  if splitRotor then
    connect(genT.flange_b, splitTorque.flange_a) annotation (Line(points={{-40,0},{-34,0},{-34,30},{-30,30}}));
    connect(splitTorque.flange_b, split.flange_a) annotation (Line(points={{-10,30},{-10,30}}));
    connect(split.flange_b, genE.flange_a) annotation (Line(points={{10,30},{34,30},{34,0},{40,0}}));
    connect(splitTorque.tau, toPu.u) annotation (Line(points={{-28,19},{-28,10},{-6,10},{-6,70},{-2,70}}, color={0,0,127}));
    connect(toPu.y, T_gen) annotation (Line(points={{21,70},{80,70},{80,110}}, color={0,0,127}));
  else
    connect(genT.flange_b, genE.flange_a) annotation (Line(points={{-40,0},{40,0}}));
    connect(zero.y, T_gen) annotation (Line(points={{71,70},{80,70},{80,110}}, color={0,0,127}));
  end if;
  annotation (Icon(graphics={Rectangle(extent={{-100,100},{100,-100}}, lineColor={0,0,0}, fillColor={255,255,255}, fillPattern=FillPattern.Solid),
        Rectangle(extent={{-50,50},{50,-50}}, lineColor={0,0,0}, fillColor={0,90,180}, fillPattern=FillPattern.Solid),
        Line(points={{-100,0},{-50,0}}), Line(points={{50,0},{100,0}}),
        Text(extent={{-90,-60},{90,-90}}, textString="2H = %H"),
        Text(extent={{-150,150},{150,120}}, textString="%name", textColor={0,0,255})}),
    Documentation(info="<html>
<p>The generator rotor as a physical mass with <b>two shaft ends</b>: the turbine shaft connects to <code>flange_a</code> and the exciter shaft to <code>flange_b</code>, as on the real machine. The swing equation lives here (torque form):</p>
<pre>J dω/dt = τ(flange_a) + τ(flange_b) − (Te + D·w/(1+w))·Tb,   J = 2H·M_b/ωm²</pre>
<p>Angles and speeds are relative to the synchronous frame (as in <code>GeneratorShaftCoupling</code>): SPEED = ω/ωm (pu), ANGLE = φ·p/2 (electrical rad).
Te comes from <code>GENDCOTorqueCoupling.TELEC</code>; SPEED and ANGLE go back to its SPEED_IN and ANGLE_IN. ANGLE0 sets the initial rotor angle.</p>
<p><b>Rigid rotor</b> (<code>splitRotor = false</code>): mathematically identical to the PMECH coupling (<code>GeneratorShaftCoupling</code> + GENDCO); used to check the new interface.
<b>Split rotor</b> (<code>splitRotor = true</code>): the rotor is two masses (alpha·H and (1&minus;alpha)·H) joined by Ksplit; the air-gap torque is shared in the same ratio. This is something the one-ended PMECH interface cannot represent; <code>T_gen</code> is the torque in the rotor body.</p>
</html>"));
end GeneratorShaftCouplingTorqueCoupling;
