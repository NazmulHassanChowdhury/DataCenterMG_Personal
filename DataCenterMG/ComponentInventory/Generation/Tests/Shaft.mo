within DataCenterMG.ComponentInventory.Generation.Tests;
package Shaft "Shaft_Scalable_v3 on its own: natural frequencies and steady-state start"
  extends Modelica.Icons.ExamplesPackage;

  model FreeChain_FBM
    "FBM six-mass shaft with the generator as a plain inertia; linearize to get the torsional modes"
    extends Modelica.Icons.Example;
    parameter FBM_Final.Data.FBMData d;
    final parameter Real wm = 2*Modelica.Constants.pi*SysData.fn;
    inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60)
      "System base deliberately different from M_b: results must not depend on it"
      annotation (Placement(transformation(extent={{-100,80},{-60,100}})));
    Generation.Shaft_Scalable_v3 shaftTurbine(N=4, M_b=d.M_b, H=d.Hturb, K=d.Kturb, steadyStateInit=false)
      annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
    Modelica.Mechanics.Rotational.Components.Inertia generator(J=2*d.Hgen*d.M_b/wm^2,
      phi(fixed=true, start=0), w(fixed=true, start=0)) "Generator mass, 2H on M_b as in GENROU"
      annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
    Generation.Shaft_Scalable_v3 shaftExciter(N=1, M_b=d.M_b, H={d.Hexc}, K={d.Kexc}, steadyStateInit=false)
      annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  initial equation
    shaftTurbine.springdamper.phi_rel = zeros(4);
    shaftTurbine.springdamper.w_rel = zeros(4);
    shaftExciter.springdamper.phi_rel = zeros(1);
    shaftExciter.springdamper.w_rel = zeros(1);
  equation
    connect(shaftTurbine.flange_b, generator.flange_a) annotation (Line(points={{-40,0},{-10,0}}));
    connect(shaftExciter.flange_b, generator.flange_b) annotation (Line(points={{40,0},{10,0}}));
    annotation (experiment(StopTime=1), Documentation(info="<html>
<p><b>How to run:</b> linearize at t = 0, e.g. <code>Modelica_LinearSystems2.ModelAnalysis.Poles(\"FBM_GGOV1.Tests.Shaft.FreeChain_FBM\")</code>.</p>
<p><b>Expected:</b> one pole pair at 0 Hz (rigid-body rotation) and torsional modes at
<b>15.71, 20.21, 25.55, 32.28, 47.46 Hz</b> with zero damping (FBM Table III data).</p></html>"));
  end FreeChain_FBM;

  model FreeChain_Kundur
    "Your DataCenterMG data (Kundur-type, 4 turbine masses + generator 0.855 s, no exciter)"
    extends Modelica.Icons.Example;
    parameter Real M_b = 555e6;
    final parameter Real wm = 2*Modelica.Constants.pi*SysData.fn;
    inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60)
      annotation (Placement(transformation(extent={{-100,80},{-60,100}})));
    Generation.Shaft_Scalable_v3 shaftTurbine(N=4, M_b=M_b, H={0.124, 0.232, 1.155, 1.192},
      K={21.8, 48.4, 75.6, 62.3}, steadyStateInit=false)
      annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
    Modelica.Mechanics.Rotational.Components.Inertia generator(J=2*0.855*M_b/wm^2,
      phi(fixed=true, start=0), w(fixed=true, start=0))
      annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  initial equation
    shaftTurbine.springdamper.phi_rel = zeros(4);
    shaftTurbine.springdamper.w_rel = zeros(4);
  equation
    connect(shaftTurbine.flange_b, generator.flange_a) annotation (Line(points={{-40,0},{-10,0}}));
    annotation (experiment(StopTime=1), Documentation(info="<html>
<p><b>Expected:</b> torsional modes <b>16.23, 24.08, 30.30, 44.00 Hz</b>.
The previous Shaft_Scalable_v2_heqk gave 14.36, 31.54, 41.10, 62.22 Hz for the same data.</p></html>"));
  end FreeChain_Kundur;

  model Loaded_FBM
    "0.9 pu turbine torque split 30/26/22/22 %, equal electrical torque on the generator: nothing may move"
    extends Modelica.Icons.Example;
    parameter FBM_Final.Data.FBMData d;
    parameter Real Tpu = 0.9;
    final parameter Real wm = 2*Modelica.Constants.pi*SysData.fn;
    final parameter Real Tb = d.M_b/wm;
    inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60)
      annotation (Placement(transformation(extent={{-100,80},{-60,100}})));
    Modelica.Blocks.Sources.Constant stageTorque[4](k=d.F*Tpu*Tb) "N.m per turbine mass"
      annotation (Placement(transformation(extent={{-90,30},{-70,50}})));
    Generation.Shaft_Scalable_v3 shaftTurbine(N=4, M_b=d.M_b, H=d.Hturb, K=d.Kturb, useTorqueInputs=true)
      annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
    Modelica.Mechanics.Rotational.Components.Inertia generator(J=2*d.Hgen*d.M_b/wm^2,
      phi(fixed=true, start=0), w(fixed=true, start=0))
      annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
    Generation.Shaft_Scalable_v3 shaftExciter(N=1, M_b=d.M_b, H={d.Hexc}, K={d.Kexc})
      annotation (Placement(transformation(extent={{60,-10},{40,10}})));
    Modelica.Mechanics.Rotational.Sources.ConstantTorque electrical(tau_constant=-Tpu*Tb)
      "Electrical torque on the generator"
      annotation (Placement(transformation(extent={{10,-10},{-10,10}}, rotation=-90, origin={0,-40})));
  equation
    connect(stageTorque.y, shaftTurbine.tau) annotation (Line(points={{-69,40},{-50,40},{-50,12}}, color={0,0,127}));
    connect(shaftTurbine.flange_b, generator.flange_a) annotation (Line(points={{-40,0},{-10,0}}));
    connect(shaftExciter.flange_b, generator.flange_b) annotation (Line(points={{40,0},{10,0}}));
    connect(electrical.flange, generator.flange_b) annotation (Line(points={{0,-30},{20,-30},{20,0},{10,0}}));
    annotation (experiment(StopTime=1, Interval=0.0005), Documentation(info="<html>
<p><b>Expected:</b> <code>shaftTurbine.T_pu</code> = <b>0.270, 0.504, 0.702, 0.900</b> pu and <code>shaftExciter.T_pu</code> = 0, all constant for the whole run.
Any oscillation means the steady-state initialization is not working.</p></html>"));
  end Loaded_FBM;
end Shaft;
