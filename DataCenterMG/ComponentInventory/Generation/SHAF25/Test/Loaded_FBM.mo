within DataCenterMG.ComponentInventory.Generation.SHAF25.Test;
model Loaded_FBM
  "0.9 pu turbine torque split 30/26/22/22 %, equal electrical torque on the generator: nothing may move"
  extends Modelica.Icons.Example;
  parameter DataCenterMG.ComponentInventory.Generation.Examples.Data.FBMData d;
  parameter Real Tpu = 0.9;
  final parameter Real wm = 2*Modelica.Constants.pi*SysData.fn;
  final parameter Real Tb = d.M_b/wm;
  inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60)
    annotation (Placement(transformation(extent={{-100,80},{-60,100}})));
  Modelica.Blocks.Sources.Constant stageTorque[4](k=d.F*Tpu*Tb) "N.m per turbine mass"
    annotation (Placement(transformation(extent={{-90,30},{-70,50}})));
  SHAF25.Shaft_Scalable shaftTurbine(
    N=4,
    M_b=d.M_b,
    H=d.Hturb,
    K=d.Kturb,
    useTorqueInputs=true)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  Modelica.Mechanics.Rotational.Components.Inertia generator(J=2*d.Hgen*d.M_b/wm^2,
    phi(fixed=true, start=0), w(fixed=true, start=0))
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  SHAF25.Shaft_Scalable shaftExciter(
    N=1,
    M_b=d.M_b,
    H={d.Hexc},
    K={d.Kexc})
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  Modelica.Mechanics.Rotational.Sources.ConstantTorque electrical(tau_constant=-Tpu*Tb)
    "Electrical torque on the generator"
    annotation (Placement(transformation(extent={{10,-10},{-10,10}}, rotation=-90, origin={0,-40})));
equation
  connect(stageTorque.y, shaftTurbine.tau) annotation (Line(points={{-69,40},{
          -50,40},{-50,8}},                                                                      color={0,0,127}));
  connect(shaftTurbine.flange_b, generator.flange_a) annotation (Line(points={{-40,0},{-10,0}}));
  connect(shaftExciter.flange_b, generator.flange_b) annotation (Line(points={{40,0},{10,0}}));
  connect(electrical.flange, generator.flange_b) annotation (Line(points={{0,-30},{20,-30},{20,0},{10,0}}));
  annotation (experiment(StopTime=1, Interval=0.0005), Documentation(info="<html>
<p><b>Goal:</b> To know wether the shaft start at a steady state, twisted and not ringing.</p>
<p><b>Expected:</b> <code>shaftTurbine.T_pu</code> = <b>0.270, 0.504, 0.702, 0.900</b> pu and <code>shaftExciter.T_pu</code> = 0, all constant for the whole run. Any oscillation means the steady-state initialization is not working.</p>
</html>"));
end Loaded_FBM;
