within DataCenterMG.ComponentInventory.Generation.SHAF25;
model Shaft_Scalable
  "N masses and N springs; the last spring ends at flange_b (the generator). Machine base, 2H, steady-state twist at start"
  extends SHAF25.BaseShaft;
  import SI = Modelica.Units.SI;
  outer OpenIPSL.Electrical.SystemBase SysData;
  parameter Integer N = 4 "Number of masses on this side of the generator";
  parameter OpenIPSL.Types.ApparentPower M_b "Machine base power, same as the generator's M_b";
  parameter Real pole_no = 2 "Number of poles";
  parameter OpenIPSL.Types.Time H[N] "Inertia constants on M_b, s (mass 1 at flange_a)";
  parameter Real K[N] "Spring constants, pu torque per electrical rad (K[N] connects mass N to the generator)";
  parameter Real Dself[N] = zeros(N) "Self damping, pu torque per pu speed";
  parameter Real Dmut[N] = zeros(N) "Mutual (spring) damping, pu torque per pu speed";
  parameter Boolean useTorqueInputs = false "Apply torque per mass through tau[N] instead of flange_a"
    annotation (Evaluate=true, choices(checkBox=true));
  parameter Boolean steadyStateInit = true "Start with each section twisted by its steady-state torque"
    annotation (Evaluate=true, choices(checkBox=true));
  final parameter SI.AngularVelocity wb = 2*Modelica.Constants.pi*SysData.fn "Electrical base speed";
  final parameter SI.AngularVelocity wm = wb*2/pole_no "Mechanical base speed";
  final parameter SI.Torque Tb = M_b/wm "Base torque";
  final parameter SI.Inertia J[N] = 2*H*M_b/wm^2 "H = J*wm^2/(2*M_b)";
  final parameter SI.RotationalSpringConstant C[N] = K*Tb*pole_no/2 "pu per electrical rad -> N.m per mechanical rad";
  final parameter SI.RotationalDampingConstant Ds[N] = Dself*Tb/wm;
  final parameter SI.RotationalDampingConstant Dm[N] = Dmut*Tb/wm;
  Modelica.Blocks.Interfaces.RealInput tau[N] if useTorqueInputs "Torque applied to each mass, N.m"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}}, rotation=-90, origin={0,120}),
        iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=-90,
        origin={0,80})));
  Modelica.Blocks.Interfaces.RealOutput T_pu[N] "Section torques, pu on M_b, positive toward the generator"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=-90, origin={0,-110}),
        iconTransformation(
        extent={{-10,-10},{10,10}},
        rotation=-90,
        origin={0,-70})));
  Modelica.Mechanics.Rotational.Components.Inertia inertia[N](J=J)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  Modelica.Mechanics.Rotational.Components.SpringDamper springdamper[N](c=C, d=Dm,
      each stateSelect=StateSelect.prefer)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  Modelica.Mechanics.Rotational.Components.Damper selfDamper[N](d=Ds)
    annotation (Placement(transformation(extent={{-40,-50},{-20,-30}})));
  Modelica.Mechanics.Rotational.Components.Fixed ground
    annotation (Placement(transformation(extent={{-20,-80},{0,-60}})));
  Modelica.Mechanics.Rotational.Sources.Torque torqueSource[N](each useSupport=false) if useTorqueInputs
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=-90, origin={-60,50})));
initial equation
  if steadyStateInit then
    der(springdamper.w_rel) = zeros(N);
    der(springdamper.phi_rel) = zeros(N);
  end if;
equation
  connect(inertia[1].flange_a, flange_a);
  for i in 1:(N-1) loop
    connect(inertia[i].flange_b, springdamper[i].flange_a);
    connect(springdamper[i].flange_b, inertia[i+1].flange_a);
  end for;
  connect(inertia[N].flange_b, springdamper[N].flange_a);
  connect(flange_b, springdamper[N].flange_b);
  for i in 1:N loop
    connect(selfDamper[i].flange_a, inertia[i].flange_a);
    connect(selfDamper[i].flange_b, ground.flange);
    connect(torqueSource[i].flange, inertia[i].flange_a);
    connect(tau[i], torqueSource[i].tau);
  end for;
  T_pu = -springdamper.tau/Tb;
  annotation (Icon(graphics={Rectangle(extent={{-100,60},{100,-60}}, lineColor={0,0,0}, fillColor={215,215,215}, fillPattern=FillPattern.Solid),
        Text(extent={{-88,-14},{92,-54}},textString="%N masses"), Text(extent={{-130,50},
              {130,10}},                                                                            textString="%name", textColor={0,0,255})}),
    Documentation(info="<html>
<p>Lumped-mass torsional shaft. Mass 1 sits at <code>flange_a</code>; spring N joins mass N to <code>flange_b</code>, which connects to the generator through <code>GeneratorShaftCoupling</code>. The generator mass itself is the swing equation inside the OpenIPSL machine.</p>
<p>It converts H and K (pu) to J and C (SI). It starts twisted and outputs the section torques <code>T_pu</code>. Per-unit to SI: J = 2&middot;H&middot;M_b/&omega;<sub>m<sup>2<sub>, C = K&middot;(M_b/&omega;m)&middot;p/2. Use the same M_b as the generator.</sub></p>
<p>Verified by <code>Shaft25.Test.</code></p>
</html>"),
    Diagram(graphics={
        Line(
          points={{-60,64},{-60,66},{-60,80},{0,80},{0,100}},
          color={28,108,200},
          pattern=LinePattern.Dash),
        Line(
          points={{-60,40},{-60,28},{-60,28},{-60,0}},
          color={28,108,200},
          pattern=LinePattern.Dash),
        Line(points={{-100,0},{-60,0}}, color={28,108,200}),
        Line(
          points={{-60,0},{-60,-40},{-40,-40}},
          color={28,108,200},
          pattern=LinePattern.Dash),
        Line(points={{-20,-40},{-10,-40},{-10,-70}}, color={28,108,200}),
        Line(points={{-40,0},{-10,0}}, color={28,108,200}),
        Line(
          points={{10,0},{100,0}},
          color={28,108,200},
          pattern=LinePattern.Dash)}));
end Shaft_Scalable;
