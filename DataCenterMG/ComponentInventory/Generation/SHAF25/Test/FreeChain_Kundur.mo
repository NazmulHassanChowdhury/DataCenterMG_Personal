within DataCenterMG.ComponentInventory.Generation.SHAF25.Test;
model FreeChain_Kundur
  "Your DataCenterMG data (Kundur-type, 4 turbine masses + generator 0.855 s, no exciter)"
  extends Modelica.Icons.Example;
  parameter Real M_b = 555e6;
  final parameter Real wm = 2*Modelica.Constants.pi*SysData.fn;
  inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60)
    annotation (Placement(transformation(extent={{-100,80},{-60,100}})));
  SHAF25.Shaft_Scalable shaftTurbine(
    N=4,
    M_b=M_b,
    H={0.124,0.232,1.155,1.192},
    K={21.8,48.4,75.6,62.3},
    steadyStateInit=false)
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
<p><b><span style=\"font-family: Arial;\">Goal:</span></b>&nbsp;This test gives the textbook (<b>Kundur</b>) frequencies.</p>
<p><b>How to run:</b> linearize at t = 0, e.g. Modelica_LinearSystems2.ModelAnalysis.Poles(&quot;DataCenterMG.ComponentInventory.Generation.SHAF25.Test.FreeChain_Kundur&quot;).</p>
<p><b>Expected:</b> torsional modes <b>16.23, 24.08, 30.30, 44.00 Hz</b>. The previous Shaft_Scalable_v2_heqk gave 14.36, 31.54, 41.10, 62.22 Hz for the same data.</p>
</html>"));
end FreeChain_Kundur;
