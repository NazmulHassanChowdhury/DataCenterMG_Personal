within DataCenterMG.ComponentInventory.Generation.GenUnit;
model GenUnitTcoupling
  "Generating unit with the physical (two-ended) generator coupling: GENDCOTorqueCoupling + IEEET1 + GGOV1 + MultiMassShaftMechInterface"
  outer OpenIPSL.Electrical.SystemBase SysData;
  parameter OpenIPSL.Types.ApparentPower M_b "Machine base power" annotation (Dialog(group="Machine and power flow"));
  parameter OpenIPSL.Types.ActivePower P_0 "Active power from power flow, W" annotation (Dialog(group="Machine and power flow"));
  parameter OpenIPSL.Types.ReactivePower Q_0 "Reactive power from power flow, var" annotation (Dialog(group="Machine and power flow"));
  parameter OpenIPSL.Types.PerUnit v_0 "Terminal voltage magnitude from power flow, pu" annotation (Dialog(group="Machine and power flow"));
  parameter OpenIPSL.Types.Angle angle_0 "Terminal voltage angle from power flow, rad" annotation (Dialog(group="Machine and power flow"));
  parameter Boolean useExciter = true "IEEET1-type exciter (true) or constant field voltage (false)"
    annotation (Evaluate=true, choices(checkBox=true), Dialog(group="Controls"));
  OpenIPSL.Interfaces.PwPin pwPin
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));
  GENDCOTorqueCoupling machine(M_b=M_b, P_0=P_0, Q_0=Q_0, v_0=v_0, angle_0=angle_0)
    "Give the machine data here (H and D are passed on to the generator rotor in shaft)"
    annotation (Placement(transformation(extent={{20,-20},{60,20}})));
  replaceable OpenIPSL.Electrical.Controls.PSSE.ES.IEEET1 exciter if useExciter
    constrainedby OpenIPSL.Electrical.Controls.PSSE.ES.BaseClasses.BaseExciter
    annotation (choicesAllMatching=true, Placement(transformation(extent={{-40,-70},{-20,-50}})));
  replaceable OpenIPSL.Electrical.Controls.PSSE.TG.GGOV1 governor
    constrainedby OpenIPSL.Electrical.Controls.PSSE.TG.GGOV1
    "Default GGOV1 parameters are OpenIPSL's; set them here"
    annotation (Placement(transformation(extent={{-80,50},{-60,70}})));
  MultiMassShaftMechInterface shaft(M_b=M_b, Hgen=machine.H, Dgen=machine.D)
    "Give Hturb, Kturb, F (and Hexc, Kexc; optionally redeclare the generator rotor) here"
    annotation (Placement(transformation(extent={{-30,44},{-10,64}})));
  Modelica.Blocks.Sources.Constant zero(k=0) if useExciter
    annotation (Placement(transformation(extent={{-86,-88},{-70,-72}})));
equation
  connect(machine.p, pwPin) annotation (Line(points={{60,0},{110,0}}, color={0,0,255}));
  connect(machine.SPEED, governor.SPEED) annotation (Line(points={{62,14},{80,14},{80,80},{-88,80},{-88,66},{-78,66}}, color={0,0,127}));
  connect(machine.PELEC, governor.PELEC) annotation (Line(points={{62,6},{86,6},{86,86},{-94,86},{-94,54},{-78,54}}, color={0,0,127}));
  connect(governor.PMECH, shaft.PMECH_TURB) annotation (Line(points={{-59,60},{-32,60}}, color={0,0,127}));
  connect(machine.TELEC, shaft.TELEC) annotation (Line(points={{18,-18},{-50,-18},{-50,54},{-32,54}}, color={0,0,127}));
  connect(machine.ANGLE0, shaft.ANGLE0) annotation (Line(points={{18,18},{-44,18},{-44,48},{-32,48}}, color={0,0,127}));
  connect(shaft.SPEED, machine.SPEED_IN) annotation (Line(points={{-9,62},{4,62},{4,12},{16,12}}, color={0,0,127}));
  connect(shaft.ANGLE, machine.ANGLE_IN) annotation (Line(points={{-9,59},{0,59},{0,4},{16,4}}, color={0,0,127}));
  if useExciter then
    connect(machine.ETERM, exciter.ECOMP) annotation (Line(points={{62,-6},{86,-6},{86,-36},{-50,-36},{-50,-60},{-41,-60}}, color={0,0,127}));
    connect(machine.EFD0, exciter.EFD0) annotation (Line(points={{62,-10},{80,-10},{80,-30},{-70,-30},{-70,-64},{-41,-64}}, color={0,0,127}));
    connect(machine.XADIFD, exciter.XADIFD) annotation (Line(points={{62,-18},{74,-18},{74,-80},{-22,-80},{-22,-71}}, color={0,0,127}));
    connect(exciter.EFD, machine.EFD) annotation (Line(points={{-19,-60},{0,-60},{0,-12},{16,-12}}, color={0,0,127}));
    connect(zero.y, exciter.VOTHSG) annotation (Line(points={{-69.2,-80},{-60,-80},{-60,-56},{-41,-56}}, color={0,0,127}));
    connect(zero.y, exciter.VOEL) annotation (Line(points={{-69.2,-80},{-30,-80},{-30,-71}}, color={0,0,127}));
    connect(zero.y, exciter.VUEL) annotation (Line(points={{-69.2,-80},{-34,-80},{-34,-71}}, color={0,0,127}));
  else
    connect(machine.EFD0, machine.EFD) annotation (Line(points={{62,-10},{80,-10},{80,-30},{0,-30},{0,-12},{16,-12}}, color={0,0,127}));
  end if;
  annotation (Icon(graphics={Rectangle(extent={{-100,100},{100,-100}}, lineColor={0,0,0}, fillColor={255,255,255}, fillPattern=FillPattern.Solid),
        Ellipse(extent={{-20,40},{60,-40}}, lineColor={0,0,0}),
        Line(points={{-6,0},{6,14},{20,0},{34,-14},{46,0}}),
        Rectangle(extent={{-90,20},{-30,-20}}, fillColor={160,160,160}, fillPattern=FillPattern.Solid),
        Rectangle(extent={{66,12},{84,-12}}, fillColor={160,160,160}, fillPattern=FillPattern.Solid),
        Line(points={{-30,0},{-20,0}}), Line(points={{60,0},{66,0}}), Line(points={{84,0},{100,0}}, color={0,0,255}),
        Text(extent={{-90,-60},{90,-90}}, textString="T-coupling"),
        Text(extent={{-150,150},{150,110}}, textString="%name", textColor={0,0,255})}),
    Documentation(info="<html>
<p>Same unit as <code>GenUnit</code>, but the generator inertia is a physical mass between the turbine and the exciter, coupled by torque (flanges) instead of PMECH:</p>
<pre>GGOV1 -> stage torques -> turbine shaft -> [generator rotor: swing equation] -> exciter shaft
                                                 |  ^ TELEC, ANGLE0
                                    SPEED, ANGLE v  |
                                         GENDCOTorqueCoupling -> pwPin</pre>
<p>Data entry is the same as for <code>GenUnit</code>: set <code>machine(...)</code> (including H and D, which are passed to the rotor),
<code>exciter(...)</code>, <code>governor(...)</code> and <code>shaft(Hturb, Kturb, F, Hexc, Kexc)</code>. Optional flexible rotor body: <code>shaft(redeclare GeneratorRotorSplit generator(alpha=0.5, Ksplit=..., Dsplit=...))</code>.</p>
<p>Check: with the default one-inertia <code>GeneratorRotor</code> this unit must reproduce <code>GenUnit</code> with <code>GENDCO</code> (see <code>Examples.GenUnitTcoupling_Case1T_GENDCO_IEEET1</code>).</p></html>"));
end GenUnitTcoupling;
