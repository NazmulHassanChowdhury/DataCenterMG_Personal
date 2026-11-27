within DataCenterMG.ComponentInventory.Generation.GenUnit;
model GenUnit
  "Generating unit: machine + exciter (optional) + GGOV1 + MultiMassShaft behind one power pin"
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
  replaceable OpenIPSL.Electrical.Machines.PSSE.GENROU machine
    constrainedby OpenIPSL.Electrical.Machines.PSSE.BaseClasses.baseMachine(
      M_b=M_b, P_0=P_0, Q_0=Q_0, v_0=v_0, angle_0=angle_0)
    "Give the machine data here (redeclare Components.GENDCO for the DC-offset torque)"
    annotation (choicesAllMatching=true, Placement(transformation(extent={{20,-20},
            {60,20}})));
  replaceable OpenIPSL.Electrical.Controls.PSSE.ES.IEEET1 exciter if useExciter
    constrainedby OpenIPSL.Electrical.Controls.PSSE.ES.BaseClasses.BaseExciter
    annotation (choicesAllMatching=true, Placement(transformation(extent={{-40,-70},
            {-20,-50}})));
  replaceable OpenIPSL.Electrical.Controls.PSSE.TG.GGOV1 governor
    constrainedby OpenIPSL.Electrical.Controls.PSSE.TG.GGOV1
    "Default GGOV1 parameters are OpenIPSL's; set them here"
    annotation (Placement(transformation(extent={{-80,50},{-60,70}})));
  MultiMassShaft shaft(M_b=M_b) "Give Hturb, Kturb, F (and Hexc, Kexc) here"
    annotation (Placement(transformation(extent={{-30,44},{-10,64}})));
  Modelica.Blocks.Sources.Constant zero(k=0) if useExciter
    annotation (Placement(transformation(extent={{-86,-88},{-70,-72}})));
equation
  connect(machine.p, pwPin) annotation (Line(points={{60,0},{110,0}}, color={0,0,255}));
  connect(machine.SPEED, governor.SPEED) annotation (Line(points={{62,14},{80,
          14},{80,80},{-88,80},{-88,66},{-78,66}},                                                                     color={0,0,127}));
  connect(machine.PELEC, governor.PELEC) annotation (Line(points={{62,6},{86,6},
          {86,86},{-94,86},{-94,54},{-78,54}},                                                                       color={0,0,127}));
  connect(governor.PMECH, shaft.PMECH_TURB) annotation (Line(points={{-59,60},{
          -32,60}},                                                                                        color={0,0,127}));
  connect(machine.SPEED, shaft.SPEED) annotation (Line(points={{62,14},{80,14},
          {80,30},{-50,30},{-50,54},{-32,54}},                                                                      color={0,0,127}));
  connect(machine.ANGLE, shaft.ANGLE) annotation (Line(points={{62,18},{70,18},
          {70,36},{-44,36},{-44,48},{-32,48}},                                                                        color={0,0,127}));
  connect(shaft.PMECH_GEN, machine.PMECH) annotation (Line(points={{-9,60},{0,
          60},{0,12},{16,12}},                                                                       color={0,0,127}));
  if useExciter then
    connect(machine.ETERM, exciter.ECOMP) annotation (Line(points={{62,-6},{86,
            -6},{86,-36},{-50,-36},{-50,-60},{-41,-60}},                                                                    color={0,0,127}));
    connect(machine.EFD0, exciter.EFD0) annotation (Line(points={{62,-10},{80,
            -10},{80,-30},{-70,-30},{-70,-64},{-41,-64}},                                                                   color={0,0,127}));
    connect(machine.XADIFD, exciter.XADIFD) annotation (Line(points={{62,-18},{
            74,-18},{74,-80},{-22,-80},{-22,-71}},                                                                  color={0,0,127}));
    connect(exciter.EFD, machine.EFD) annotation (Line(points={{-19,-60},{0,-60},
            {0,-12},{16,-12}},                                                                      color={0,0,127}));
    connect(zero.y, exciter.VOTHSG) annotation (Line(points={{-69.2,-80},{-60,
            -80},{-60,-56},{-41,-56}},                                                                   color={0,0,127}));
    connect(zero.y, exciter.VOEL) annotation (Line(points={{-69.2,-80},{-30,-80},
            {-30,-71}},                                                                      color={0,0,127}));
    connect(zero.y, exciter.VUEL) annotation (Line(points={{-69.2,-80},{-34,-80},
            {-34,-71}},                                                                      color={0,0,127}));
  else
    connect(machine.EFD0, machine.EFD) annotation (Line(points={{62,-10},{80,
            -10},{80,-30},{0,-30},{0,-12},{16,-12}},                                                                    color={0,0,127}));
  end if;
  annotation (Icon(graphics={Rectangle(extent={{-100,100},{100,-100}}, lineColor={0,0,0}, fillColor={255,255,255}, fillPattern=FillPattern.Solid),
        Ellipse(extent={{-20,40},{60,-40}}, lineColor={0,0,0}),
        Line(points={{-6,0},{6,14},{20,0},{34,-14},{46,0}}),
        Rectangle(extent={{-90,20},{-30,-20}}, fillColor={160,160,160}, fillPattern=FillPattern.Solid),
        Line(points={{-30,0},{-20,0}}), Line(points={{60,0},{100,0}}, color={0,0,255}),
        Text(extent={{-150,150},{150,110}}, textString="%name", textColor={0,0,255})}),
    Documentation(info="<html>
<p>A generating unit for system models, in the style of OpenIPSL's <code>Plant</code>, with the rotor train in the PMECH line:</p>
<pre>GGOV1 -> MultiMassShaft -> machine (GENROU | GENDCO | ...) -> pwPin
                      ^ SPEED, ANGLE from the machine
machine <-> IEEET1 (or constant field voltage)</pre>
<p>Set: power flow (P_0, Q_0, v_0, angle_0), <code>machine(...)</code> data, <code>governor(...)</code> data, <code>exciter(...)</code> data and
<code>shaft(Hturb=..., Kturb=..., F=..., Hexc=..., Kexc=...)</code>. Use the same M_b everywhere (it is passed down for you).</p>
<p>Verified by <code>Examples.GenUnit_*</code>, which must reproduce the component-level FBM examples exactly.</p></html>"));
end GenUnit;
