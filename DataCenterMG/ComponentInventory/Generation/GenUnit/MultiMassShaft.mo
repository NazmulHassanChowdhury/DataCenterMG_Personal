within DataCenterMG.ComponentInventory.Generation.GenUnit;
model MultiMassShaft
  "Turbine shaft + exciter shaft + stage-torque split + coupling in one block: sits in the PMECH line between governor and machine"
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
  parameter Boolean useExciterMass = true "Model the exciter as a separate mass"
    annotation (Evaluate=true, choices(checkBox=true), Dialog(group="Exciter side"));
  parameter OpenIPSL.Types.Time Hexc = 0.0342165 "Exciter inertia on M_b, s"
    annotation (Dialog(group="Exciter side", enable=useExciterMass));
  parameter Real Kexc = 2.822 "GEN-EXC spring, pu torque per electrical rad"
    annotation (Dialog(group="Exciter side", enable=useExciterMass));
  parameter Real DselfExc = 0 "Self damping, pu" annotation (Dialog(group="Exciter side", enable=useExciterMass));
  parameter Real DmutExc = 0 "Mutual damping, pu" annotation (Dialog(group="Exciter side", enable=useExciterMass));
  Modelica.Blocks.Interfaces.RealInput PMECH_TURB "Turbine output from the governor, pu on M_b"
    annotation (Placement(transformation(extent={{-140,40},{-100,80}})));
  Modelica.Blocks.Interfaces.RealInput SPEED "Machine speed deviation, pu (machine.SPEED)"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}})));
  Modelica.Blocks.Interfaces.RealInput ANGLE "Machine rotor angle, rad (machine.ANGLE)"
    annotation (Placement(transformation(extent={{-140,-80},{-100,-40}})));
  Modelica.Blocks.Interfaces.RealOutput PMECH_GEN "Net shaft power into the generator mass, pu (to machine.PMECH)"
    annotation (Placement(transformation(extent={{100,50},{120,70}})));
  Modelica.Blocks.Interfaces.RealOutput T_turb[Nturb] "Turbine section torques, pu (T_turb[Nturb] = last mass to generator)"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));
  Modelica.Blocks.Interfaces.RealOutput T_exc "GEN-EXC torque, pu (0 without an exciter mass)"
    annotation (Placement(transformation(extent={{100,-70},{120,-50}})));
  PowerToStageTorque stage(
    N=Nturb,
    F=F,
    M_b=M_b,
    pole_no=pole_no)
    annotation (Placement(transformation(extent={{-80,40},{-40,80}})));
  SHAF25.Shaft_Scalable shaftTurbine(
    N=Nturb,
    M_b=M_b,
    pole_no=pole_no,
    H=Hturb,
    K=Kturb,
    Dself=DselfTurb,
    Dmut=DmutTurb,
    useTorqueInputs=true)
    annotation (Placement(transformation(extent={{-30,36},{-10,56}})));
  SHAF25.Shaft_Scalable shaftExciter(
    N=1,
    M_b=M_b,
    pole_no=pole_no,
    H={Hexc},
    K={Kexc},
    Dself={DselfExc},
    Dmut={DmutExc}) if useExciterMass
    annotation (Placement(transformation(extent={{70,36},{50,56}})));
  GeneratorShaftCoupling coupling(M_b=M_b, pole_no=pole_no)
    annotation (Placement(transformation(extent={{-20,-28},{20,12}})));
  Modelica.Blocks.Sources.Constant noExciter(k=0) if not useExciterMass
    annotation (Placement(transformation(extent={{30,-70},{50,-50}})));
equation
  connect(PMECH_TURB, stage.PMECH) annotation (Line(points={{-120,60},{-84,60}}, color={0,0,127}));
  connect(stage.tau, shaftTurbine.tau) annotation (Line(points={{-38,60},{-20,
          60},{-20,54}},                                                                     color={0,0,127}));
  connect(shaftTurbine.flange_b, coupling.flange) annotation (Line(points={{-10,46},
          {0,46},{0,12}}));
  connect(shaftExciter.flange_b, coupling.flange) annotation (Line(points={{50,46},
          {0,46},{0,12}}));
  connect(SPEED, coupling.SPEED) annotation (Line(points={{-120,0},{-24,0}},                     color={0,0,127}));
  connect(ANGLE, coupling.ANGLE) annotation (Line(points={{-120,-60},{-34,-60},
          {-34,-16},{-24,-16}},                                                                      color={0,0,127}));
  connect(coupling.PMECH, PMECH_GEN) annotation (Line(points={{22,-8},{80,-8},{
          80,60},{110,60}},                                                                        color={0,0,127}));
  connect(shaftTurbine.T_pu, T_turb) annotation (Line(points={{-20,39},{-20,28},
          {90,28},{90,0},{110,0}},                                                                       color={0,0,127}));
  connect(shaftExciter.T_pu[1], T_exc) annotation (Line(points={{60,39},{60,-60},
          {110,-60}},                                                                        color={0,0,127}));
  connect(noExciter.y, T_exc) annotation (Line(points={{51,-60},{110,-60}},                   color={0,0,127}));
  annotation (Icon(graphics={Rectangle(extent={{-100,100},{100,-100}}, lineColor={0,0,0}, fillColor={235,235,235}, fillPattern=FillPattern.Solid),
        Rectangle(extent={{-80,15},{-60,-15}}, fillColor={160,160,160}, fillPattern=FillPattern.Solid),
        Rectangle(extent={{-40,15},{-20,-15}}, fillColor={160,160,160}, fillPattern=FillPattern.Solid),
        Rectangle(extent={{0,15},{20,-15}}, fillColor={160,160,160}, fillPattern=FillPattern.Solid),
        Rectangle(extent={{40,25},{70,-25}}, fillColor={0,90,180}, fillPattern=FillPattern.Solid),
        Line(points={{-60,0},{-40,0}}), Line(points={{-20,0},{0,0}}), Line(points={{20,0},{40,0}}),
        Text(extent={{-62,-60},{60,-80}}, textString="%Nturb + GEN + EXC"),
        Text(extent={{-150,150},{150,110}}, textString="%name", textColor={0,0,255})}),
    Documentation(info="<html>
<p>One block for the whole rotor train. Wire it like this:</p>
<pre>governor.PMECH -&gt; PMECH_TURB      PMECH_GEN -&gt; machine.PMECH
machine.SPEED  -&gt; SPEED
machine.ANGLE  -&gt; ANGLE</pre>
<p>Inside: <code>PowerToStageTorque</code> splits PMECH_TURB by F into N.m per turbine mass, <code>Shaft_Scalable</code> models the turbine and (optionally) the exciter side, and <code>GeneratorShaftCoupling</code> ties both to the machine. The generator mass is the machine&apos;s own H.</p>
<p>Verified by <code>Tests.Coupling.SMIB_MultiMassShaft</code> (compare with <code>Tests.Coupling.SMIB_LumpedMass</code>).</p>
</html>"),
    Diagram(graphics={Rectangle(
          extent={{28,90},{74,-80}},
          lineColor={0,0,255},
          pattern=LinePattern.Dash), Text(
          extent={{28,90},{74,60}},
          textColor={0,0,255},
          textString="If exciter mass is 
used then the 
torque of the exciter 
will be nonzero. 
Otherwise it's zero.")}));
end MultiMassShaft;
