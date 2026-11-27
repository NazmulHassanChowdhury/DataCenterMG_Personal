within DataCenterMG.ComponentInventory.Generation.SHAF25.Test;
model FreeChain_FBM
  "FBM six-mass shaft with the generator as a plain inertia; linearize to get the torsional modes"
  extends Modelica.Icons.Example;
  parameter DataCenterMG.ComponentInventory.Generation.Examples.Data.FBMData d;
  final parameter Real wm = 2*Modelica.Constants.pi*SysData.fn;
  inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60)
    "System base deliberately different from M_b: results must not depend on it"
    annotation (Placement(transformation(extent={{-100,80},{-60,100}})));
  SHAF25.Shaft_Scalable shaftTurbine(
    N=4,
    M_b=d.M_b,
    H=d.Hturb,
    K=d.Kturb,
    steadyStateInit=false)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  Modelica.Mechanics.Rotational.Components.Inertia generator(J=2*d.Hgen*d.M_b/wm^2,
    phi(fixed=true, start=0), w(fixed=true, start=0)) "Generator mass, 2H on M_b as in GENROU"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  SHAF25.Shaft_Scalable shaftExciter(
    N=1,
    M_b=d.M_b,
    H={d.Hexc},
    K={d.Kexc},
    steadyStateInit=false)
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
<p><b>Goal:</b> This test check the inertia and spring conversions. If the conversions are correct, then the Modes must equal the FBM paper.</p>
<p><b>How to run:</b> linearize at t = 0, e.g. <code>Modelica_LinearSystems2.ModelAnalysis.Poles(&quot;DataCenterMG.ComponentInventory.Generation.SHAF25.Test.FreeChain_FBM&quot;)</code>.</p>
<p><b>Expected:</b> one pole pair at 0 Hz (rigid-body rotation) and torsional modes at <b>15.71, 20.21, 25.55, 32.28, 47.46 Hz</b> with zero damping (FBM Table III data).</p>
</html>"),
    __Dymola_Commands(file=
          "modelica://DataCenterMG/Results/GenShaf25Test_FreeChain_FBM_Modes.mos"
        "FreeChain_FBM_Modes"));
end FreeChain_FBM;
