within DataCenterMG.ComponentInventory.DataCenterLoads.Examples;
model SMIB_DataCenter
  "AI data center on an infinite bus: AI-training pulses, then a voltage sag that trips and restarts the cooling"
  extends Modelica.Icons.Example;
  inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60)
    annotation (Placement(transformation(extent={{-100,80},{-60,100}})));
  OpenIPSL.Electrical.Buses.InfiniteBus infiniteBus(v_0=1, angle_0=0)
    annotation (Placement(transformation(extent={{-90,-10},{-70,10}})));
  OpenIPSL.Electrical.Buses.Bus GRID annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  OpenIPSL.Electrical.Branches.PwLine line(R=0.001, X=0.1, G=0, B=0)
    annotation (Placement(transformation(extent={{-26,-4},{-14,4}})));
  OpenIPSL.Electrical.Buses.Bus DC(v_0=dataCenter.v_0, angle_0=dataCenter.angle_0)
    annotation (Placement(transformation(extent={{0,-10},{20,10}})));
  Loads.DataCenterLoad dataCenter(
    P_0=80e6,
    Q_0=10e6,
    v_0=0.9857536,
    angle_0=-0.08114376,
    PUE=1.3,
    f_support=0.05,
    f_slow=1,
    n_fast=10,
    D_slow=0.7,
    D_fast=0.5,
    P_compute=1.0,
    P_rest=0.6,
    T_step=0.005,
    t_start=1,
    V_trip=0.7,
    T_hold=0.02,
    T_restart=2,
    V_reset=0.9,
    R_ramp=0.5) annotation (Placement(transformation(extent={{0,-50},{20,-30}})));
  OpenIPSL.Electrical.Events.PwFault fault(R=0, X=0.08, t1=4, t2=4.15)
    annotation (Placement(transformation(extent={{30,-30},{50,-10}})));
equation
  connect(infiniteBus.p, GRID.p) annotation (Line(points={{-70,0},{-50,0}}, color={0,0,255}));
  connect(GRID.p, line.p) annotation (Line(points={{-50,0},{-25.4,0}}, color={0,0,255}));
  connect(line.n, DC.p) annotation (Line(points={{-14.6,0},{10,0}}, color={0,0,255}));
  connect(dataCenter.p, DC.p) annotation (Line(points={{10,-30},{10,0}}, color={0,0,255}));
  connect(fault.p, DC.p) annotation (Line(points={{33,-20},{26,-20},{26,0},{10,0}}, color={0,0,255}));
  annotation (experiment(StopTime=12, Interval=0.001),
    Documentation(info="<html>
<p>An 80&nbsp;MW (at compute loading), PUE&nbsp;1.3 AI data center fed from an
infinite bus through <code>X = 0.1</code>&nbsp;pu (100&nbsp;MVA base). The power-flow
point (<code>v_0</code>, <code>angle_0</code>) is the solution at compute loading.</p>
<ul>
<li>t = 1 s: AI-training pulses start (1&nbsp;Hz compute/rest, 10&nbsp;Hz compute
blocks, 0.6&nbsp;pu resting load).</li>
<li>t = 4&ndash;4.15 s: inductive fault at the data center bus (sag to &asymp;0.45&nbsp;pu);
the cooling load drops out after 20&nbsp;ms, restarts 2&nbsp;s later and ramps back at
0.5&nbsp;pu/s.</li>
</ul>
<p>Plot <code>dataCenter.P</code>, <code>dataCenter.Q</code>, <code>dataCenter.v</code>,
<code>dataCenter.coolingLoad.kConnected</code>.</p>
<p><b>Expected:</b> v = 0.986 pu at the start, 0.44 pu during the fault, 0.99 pu straight after clearing at 4.15 s.
Cooling: out at about 4.02 s, restarts at about 6.17 s (2 s later, v &ge; 0.9), fully back by about 8.2 s. The IT load keeps pulsing throughout.
Dymola: no solver warnings, well under 1 s of CPU time.</p>
<p>To find which load causes a problem, use <code>SMIB_SeparateLoads</code> (each load on its own branch with a breaker) and its single-load variants.</p>
</html>"));
end SMIB_DataCenter;
