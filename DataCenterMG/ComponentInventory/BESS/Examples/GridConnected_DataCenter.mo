within DataCenterMG.ComponentInventory.BESS.Examples;
model GridConnected_DataCenter
  "SMIB_DataCenter with a 50 MVA REGFM_A1 BESS at the data center bus: the BESS buffers the AI pulses and supports the voltage in the fault"
  extends Modelica.Icons.Example;
  inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60)
    annotation (Placement(transformation(extent={{-100,80},{-60,100}})));
  OpenIPSL.Electrical.Buses.InfiniteBus infiniteBus(v_0=1, angle_0=0)
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  OpenIPSL.Electrical.Buses.Bus GRID annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));
  OpenIPSL.Electrical.Branches.PwLine line(R=0.001, X=0.1, G=0, B=0)
    annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  OpenIPSL.Electrical.Buses.Bus DC(v_0=dataCenter.v_0, angle_0=dataCenter.angle_0)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  DataCenterMG.ComponentInventory.DataCenterLoads.Loads.DataCenterLoad dataCenter(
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
    R_ramp=0.5) "Same site as DataCenterLoads.Examples.SMIB_DataCenter"
    annotation (Placement(transformation(extent={{10,-50},{30,-30}})));
  DataCenterMG.ComponentInventory.BESS.REGFMA1_BESS bess(
    M_b=50e6,
    P_0=0,
    Q_0=0,
    v_0=dataCenter.v_0,
    angle_0=dataCenter.angle_0) "50 MVA grid-forming BESS, idle at the power-flow point"
    annotation (Placement(transformation(extent={{80,-15},{50,15}})));
  OpenIPSL.Electrical.Events.PwFault fault(R=0, X=0.08, t1=4, t2=4.15)
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
equation
  connect(infiniteBus.p, GRID.p) annotation (Line(points={{-80,0},{-60,0}}, color={0,0,255}));
  connect(GRID.p, line.p) annotation (Line(points={{-60,0},{-39,0}}, color={0,0,255}));
  connect(line.n, DC.p) annotation (Line(points={{-21,0},{0,0}}, color={0,0,255}));
  connect(DC.p, dataCenter.p) annotation (Line(points={{0,0},{0,-20},{20,-20},{20,-30}}, color={0,0,255}));
  connect(DC.p, fault.p) annotation (Line(points={{0,0},{0,-20},{-12,-20},{-12,-40},{-11.6667,-40}}, color={0,0,255}));
  connect(bess.p, DC.p) annotation (Line(points={{48.5,0},{0,0}}, color={0,0,255}));
  connect(bess.Pref0, bess.Pref) annotation (Line(points={{71,-15.75},{71,-24},{90,-24},{90,-9},{81.5,-9}}, color={0,0,127}));
  connect(bess.Vref0, bess.Vref) annotation (Line(points={{59,-15.75},{59,-28},{94,-28},{94,9},{81.5,9}}, color={0,0,127}));
  annotation (experiment(StopTime=12, Interval=0.001, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p><code>DataCenterLoads.Examples.SMIB_DataCenter</code> (80 MW AI data center, infinite bus behind X = 0.1 pu) with a
50 MVA REGFM_A1 BESS (<code>BESS.REGFMA1_BESS</code>) connected at the data center bus.
The BESS starts idle (<code>P_0 = Q_0 = 0</code>), so the power flow of <code>SMIB_DataCenter</code> is unchanged.</p>
<ul>
<li>t = 1 s: AI-training pulses start. The BESS is a voltage source behind X_d, so it takes a share of every load step at once; the P-f droop then hands it back to the grid.</li>
<li>t = 4&ndash;4.15 s: inductive fault at the data center bus. The BESS feeds reactive current, its current is clamped at Imax = 2 pu; the cooling drops out and restarts as in <code>SMIB_DataCenter</code>.</li>
</ul>
<p>Compare with <code>SMIB_DataCenter</code>: plot <code>line.p.ir</code> (grid current), <code>DC.v</code>, <code>bess.P_meas</code>, <code>bess.Q_meas</code>,
<code>bess.currentLimiter.I_mag</code>, <code>dataCenter.coolingLoad.kConnected</code>.</p>
</html>"));
end GridConnected_DataCenter;
