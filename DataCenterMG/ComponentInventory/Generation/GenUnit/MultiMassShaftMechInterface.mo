within DataCenterMG.ComponentInventory.Generation.GenUnit;
model MultiMassShaftMechInterface
  "Rotor train with the generator inertia physically between turbine and exciter: stage torques -> turbine shaft -> generator rotor (two ends) -> exciter shaft"
  outer OpenIPSL.Electrical.SystemBase SysData;
  parameter OpenIPSL.Types.ApparentPower M_b "Machine base power, same as the generator's M_b";
  parameter Real pole_no = 2 "Number of poles";
  parameter Integer Nturb = 4 "Number of turbine masses";
  parameter OpenIPSL.Types.Time Hturb[Nturb] "Turbine inertias on M_b, s (mass 1 farthest from the generator)"
    annotation (Dialog(group="Turbine side"));
  parameter Real Kturb[Nturb] "Turbine springs, pu torque per electrical rad (Kturb[Nturb] = last mass to generator)"
    annotation (Dialog(group="Turbine side"));
  parameter Real F[Nturb] "Share of PMECH applied to each turbine mass (sum = 1)"
    annotation (Dialog(group="Turbine side"));
  parameter Real DselfTurb[Nturb] = zeros(Nturb) "Self damping, pu" annotation (Dialog(group="Turbine side"));
  parameter Real DmutTurb[Nturb] = zeros(Nturb) "Mutual damping, pu" annotation (Dialog(group="Turbine side"));
  parameter OpenIPSL.Types.Time Hgen "Generator rotor inertia on M_b, s" annotation (Dialog(group="Generator rotor"));
  parameter Real Dgen = 0 "Generator speed damping, pu (OpenIPSL D)" annotation (Dialog(group="Generator rotor"));
  parameter Boolean useExciterMass = true "Model the exciter as a separate mass"
    annotation (Evaluate=true, choices(checkBox=true), Dialog(group="Exciter side"));
  parameter OpenIPSL.Types.Time Hexc = 0.0342165 "Exciter inertia on M_b, s"
    annotation (Dialog(group="Exciter side", enable=useExciterMass));
  parameter Real Kexc = 2.822 "GEN-EXC spring, pu torque per electrical rad"
    annotation (Dialog(group="Exciter side", enable=useExciterMass));
  parameter Real DselfExc = 0 "Self damping, pu" annotation (Dialog(group="Exciter side", enable=useExciterMass));
  parameter Real DmutExc = 0 "Mutual damping, pu" annotation (Dialog(group="Exciter side", enable=useExciterMass));
  final parameter Integer Nm = Nturb + 2 + (if useExciterMass then 1 else 0) "Number of entries in PHI";
  Modelica.Blocks.Interfaces.RealInput PMECH_TURB "Turbine output from the governor, pu on M_b"
    annotation (Placement(transformation(extent={{-140,40},{-100,80}})));
  Modelica.Blocks.Interfaces.RealInput TELEC "Air-gap torque, pu (machine.TELEC)"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}})));
  Modelica.Blocks.Interfaces.RealInput ANGLE0 "Initial rotor angle, rad (machine.ANGLE0)"
    annotation (Placement(transformation(extent={{-140,-80},{-100,-40}})));
  Modelica.Blocks.Interfaces.RealOutput SPEED "Rotor speed deviation, pu (to machine.SPEED_IN and the governor)"
    annotation (Placement(transformation(extent={{100,70},{120,90}})));
  Modelica.Blocks.Interfaces.RealOutput ANGLE "Rotor angle, rad (to machine.ANGLE_IN)"
    annotation (Placement(transformation(extent={{100,40},{120,60}})));
  Modelica.Blocks.Interfaces.RealOutput T_turb[Nturb] "Turbine section torques, pu (T_turb[Nturb] = last mass to generator)"
    annotation (Placement(transformation(extent={{100,10},{120,30}}),
        iconTransformation(extent={{100,0},{120,20}})));
  Modelica.Blocks.Interfaces.RealOutput T_exc "GEN-EXC torque, pu (0 without an exciter mass)"
    annotation (Placement(transformation(extent={{100,-30},{120,-10}}),
        iconTransformation(extent={{100,-40},{120,-20}})));
  Modelica.Blocks.Interfaces.RealOutput T_gen "Torque in the generator rotor body, pu (0 for a rigid rotor)"
    annotation (Placement(transformation(extent={{100,-60},{120,-40}}),
        iconTransformation(extent={{100,-70},{120,-50}})));
  Modelica.Blocks.Interfaces.RealOutput PHI[Nm]
    "Mass angles for mode shapes, electrical rad: turbine masses 1..Nturb, generator turbine side, generator exciter side, exciter"
    annotation (Placement(transformation(extent={{100,-90},{120,-70}}),
        iconTransformation(extent={{100,-100},{120,-80}})));
  PowerToStageTorque stage(N=Nturb, F=F, M_b=M_b, pole_no=pole_no)
    annotation (Placement(transformation(extent={{-80,40},{-40,80}})));
  SHAF25.Shaft_Scalable shaftTurbine(N=Nturb, M_b=M_b, pole_no=pole_no, H=Hturb, K=Kturb,
    Dself=DselfTurb, Dmut=DmutTurb, useTorqueInputs=true)
    annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  replaceable GeneratorRotor generator
    constrainedby BaseClasses.PartialGeneratorRotor(M_b=M_b, pole_no=pole_no, H=Hgen, D=Dgen)
    "Generator rotor: GeneratorRotor (one inertia, default) or GeneratorRotorSplit (two halves joined by a spring)"
    annotation (choicesAllMatching=true, Dialog(group="Generator rotor"),
      Placement(transformation(extent={{-20,-20},{20,20}})));
  SHAF25.Shaft_Scalable shaftExciter(N=1, M_b=M_b, pole_no=pole_no, H={Hexc}, K={Kexc},
    Dself={DselfExc}, Dmut={DmutExc}) if useExciterMass
    annotation (Placement(transformation(extent={{80,-10},{60,10}})));
  Modelica.Mechanics.Rotational.Sensors.AngleSensor excAngle if useExciterMass
    annotation (Placement(transformation(extent={{10,10},{-10,-10}},
        rotation=0,
        origin={70,-46})));
  Modelica.Blocks.Math.Gain excAnglePu(k=pole_no/2) if useExciterMass
    annotation (Placement(transformation(extent={{10,-10},{-10,10}},
        rotation=90,
        origin={50,-64})));
  Modelica.Blocks.Sources.Constant noExciter(k=0) if not useExciterMass
    annotation (Placement(transformation(extent={{40,-30},{60,-10}})));
equation
  PHI[1:Nturb] = shaftTurbine.inertia.phi*pole_no/2;
  PHI[Nturb + 1:Nturb + 2] = generator.PHI;
  connect(PMECH_TURB, stage.PMECH) annotation (Line(points={{-120,60},{-84,60}}, color={0,0,127}));
  connect(stage.tau, shaftTurbine.tau) annotation (Line(points={{-38,60},{-30,
          60},{-30,16},{-40,16},{-40,8}},                                                    color={0,0,127}));
  connect(shaftTurbine.flange_b, generator.flange_a) annotation (Line(points={{-30,0},
          {-20,0}}));
  connect(shaftExciter.flange_b, generator.flange_b) annotation (Line(points={{60,0},{
          20,0}}));
  connect(TELEC, generator.TELEC) annotation (Line(points={{-120,0},{-80,0},{
          -80,-34},{-8,-34},{-8,-24}},                                                                    color={0,0,127}));
  connect(ANGLE0, generator.ANGLE0) annotation (Line(points={{-120,-60},{8,-60},
          {8,-24}},                                                                         color={0,0,127}));
  connect(generator.SPEED, SPEED) annotation (Line(points={{-8,22},{-8,80},{110,
          80}},                                                                       color={0,0,127}));
  connect(generator.ANGLE, ANGLE) annotation (Line(points={{8,22},{8,50},{110,
          50}},                                                                       color={0,0,127}));
  connect(generator.T_gen, T_gen) annotation (Line(points={{16,22},{16,34},{90,
          34},{90,-50},{110,-50}},                                                                      color={0,0,127}));
  connect(shaftTurbine.T_pu, T_turb) annotation (Line(points={{-40,-7},{-40,-50},
          {30,-50},{30,20},{110,20}},                                                                        color={0,0,127}));
  if useExciterMass then
    connect(shaftExciter.T_pu[1], T_exc) annotation (Line(points={{70,-7},{70,
            -20},{110,-20}},                                                                                   color={0,0,127}));
    connect(excAngle.flange, shaftExciter.flange_a) annotation (Line(points={{80,-46},
            {84,-46},{84,0},{80,0}}));
    connect(excAngle.phi, excAnglePu.u) annotation (Line(points={{59,-46},{50,
            -46},{50,-52}},                                                          color={0,0,127}));
    connect(excAnglePu.y, PHI[Nm]) annotation (Line(points={{50,-75},{50,-80},{
            110,-80}},                                                                             color={0,0,127}));
  else
    connect(noExciter.y, T_exc) annotation (Line(points={{61,-20},{110,-20}},                   color={0,0,127}));
  end if;
  annotation (Icon(graphics={Rectangle(extent={{-100,100},{100,-100}}, lineColor={0,0,0}, fillColor={235,235,235}, fillPattern=FillPattern.Solid),
        Rectangle(extent={{-84,15},{-68,-15}}, fillColor={160,160,160}, fillPattern=FillPattern.Solid),
        Rectangle(extent={{-56,15},{-40,-15}}, fillColor={160,160,160}, fillPattern=FillPattern.Solid),
        Rectangle(extent={{-20,30},{20,-30}}, fillColor={0,90,180}, fillPattern=FillPattern.Solid),
        Rectangle(extent={{50,12},{66,-12}}, fillColor={160,160,160}, fillPattern=FillPattern.Solid),
        Line(points={{-68,0},{-56,0}}), Line(points={{-40,0},{-20,0}}), Line(points={{20,0},{50,0}}),
        Text(extent={{-90,-40},{90,-80}}, textString="%Nturb | GEN | EXC"),
        Text(extent={{-150,150},{150,110}}, textString="%name", textColor={0,0,255})}),
    Documentation(info="<html>
<p>Rotor train with the generator rotor <b>physically between</b> the turbine and the exciter. Use it with <code>GENDCOTorqueCoupling</code>:</p>
<pre>governor.PMECH -> PMECH_TURB     SPEED -> machine.SPEED_IN, governor.SPEED
machine.TELEC  -> TELEC          ANGLE -> machine.ANGLE_IN
machine.ANGLE0 -> ANGLE0</pre>
<p>Inside: <code>PowerToStageTorque</code> (stage split) &rarr; <code>SHAF25.Shaft_Scalable</code> (turbine) &rarr; <code>generator</code> (generator rotor with two ends and the swing equation) &rarr; <code>SHAF25.Shaft_Scalable</code> (exciter, N = 1).</p>
<p>Compared with <code>MultiMassShaft</code> the generator inertia (Hgen) is here, not in the machine. With the default <code>GeneratorRotor</code> (one inertia) the two are mathematically identical.
For a flexible rotor body use <code>redeclare GeneratorRotorSplit generator(alpha=0.5, Ksplit=..., Dsplit=...)</code>.</p>
<p><code>PHI</code> gives the angle of every mass (including the generator) for mode-shape analysis: linearize with PHI as outputs, then mode shape = C&middot;V.</p></html>"),
    Diagram(graphics={
        Text(
          extent={{-50,-80},{30,-100}},
          textColor={0,0,255},
          textString="If exciter mass is used then the torque of the 
exciter will be nonzero. Otherwise it's zero."),
        Rectangle(
          extent={{36,10},{86,-36}},
          lineColor={0,0,255},
          pattern=LinePattern.Dash),
        Line(
          points={{36,-36},{22,-80}},
          color={0,0,255},
          pattern=LinePattern.Dash,
          arrow={Arrow.None,Arrow.Filled}),
        Rectangle(
          extent={{-60,-80},{40,-100}},
          lineColor={0,0,255},
          pattern=LinePattern.Dash)}));
end MultiMassShaftMechInterface;
