within DataCenterMG.ComponentInventory.BESS.Examples;
model Islanded_DataCenter
  "Islanded data center supplied only by a 100 MVA REGFM_A1 BESS: frequency set by the P-f droop, AI pulses and a fault"
  extends Modelica.Icons.Example;
  inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60)
    annotation (Placement(transformation(extent={{-100,80},{-60,100}})));
  OpenIPSL.Electrical.Buses.Bus DC(v_0=1.0, angle_0=0)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  DataCenterMG.ComponentInventory.DataCenterLoads.Loads.DataCenterLoad dataCenter(
    P_0=80e6,
    Q_0=10e6,
    v_0=1.0,
    angle_0=0,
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
    M_b=100e6,
    P_0=80e6,
    Q_0=10e6,
    v_0=1.0,
    angle_0=0) "100 MVA grid-forming BESS, the only source of the island"
    annotation (Placement(transformation(extent={{-80,-15},{-50,15}})));
  OpenIPSL.Electrical.Events.PwFault fault(R=0, X=0.2, t1=4, t2=4.15)
    "X = 0.2 pu: with X = 0.08 pu (as in SMIB_DataCenter) Dymola cannot find consistent restart conditions at the clearing, see the documentation"
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
equation
  connect(DC.p, dataCenter.p) annotation (Line(points={{0,0},{0,-20},{20,-20},{20,-30}}, color={0,0,255}));
  connect(DC.p, fault.p) annotation (Line(points={{0,0},{0,-20},{-12,-20},{-12,-40},{-11.6667,-40}}, color={0,0,255}));
  connect(bess.p, DC.p) annotation (Line(points={{-48.5,0},{0,0}}, color={0,0,255}));
  connect(bess.Pref0, bess.Pref) annotation (Line(points={{-59,-15.75},{-59,-24},{-90,-24},{-90,-9},{-81.5,-9}}, color={0,0,127}));
  connect(bess.Vref0, bess.Vref) annotation (Line(points={{-71,-15.75},{-71,-28},{-94,-28},{-94,9},{-81.5,9}}, color={0,0,127}));
  annotation (experiment(StopTime=12, Interval=0.001, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>The 80 MW AI data center of <code>SMIB_DataCenter</code>, now <b>islanded</b>: its only source is a 100 MVA REGFM_A1 BESS
(<code>BESS.REGFMA1_BESS</code>) at the data center bus. There is no infinite bus; the BESS sets the voltage and, through its P-f droop, the frequency
(<code>bess.omega_dev</code>, pu: a load increase of 0.1 pu lowers the frequency by mp&middot;0.1 = 0.001 pu).</p>
<ul>
<li>t = 1 s: AI-training pulses start; every pulse is a power step of the BESS and a frequency step of about mp&middot;&Delta;P.</li>
<li>t = 4&ndash;4.15 s: inductive fault (X = 0.2 pu) at the data center bus. The BESS current is clamped at Imax = 2 pu; the cooling drops out and restarts.</li>
</ul>
<p><b>Expected (Dymola 2026x, OpenIPSL master):</b> P = 0.80 pu at the start; once the pulses start the mean load is lower than the dispatch, so the droop raises the frequency to
omega_dev &asymp; +0.0025 pu (+0.15 Hz). In the fault: DC.v &asymp; 0.34 pu, <code>bess.currentLimiter.I_mag</code> = 2.0 pu (clamped) for the whole fault, omega_dev up to +0.0059 pu.
After clearing: v = 0.90 pu at 4.2 s, 0.99 pu at 4.5 s; cooling restarts at about 6.2 s and is back by about 8.2 s.</p>
<p><b>Open issue:</b> with the fault of <code>SMIB_DataCenter</code> (X = 0.08 pu, v &asymp; 0.15 pu in the fault) the simulation stops at the clearing (4.15 s):
&quot;Finding consistent restart conditions failed&quot;, the clamp leaving its limit at the same event as the loads leaving their low-voltage characteristic.
The same happens with the virtual-resistor limiter and with the cooling trip disabled. To be discussed with the REGFM_A1 author.</p>
<p>Plot <code>bess.P_meas</code>, <code>bess.omega_dev</code>, <code>DC.v</code>, <code>bess.currentLimiter.I_mag</code>, <code>dataCenter.coolingLoad.kConnected</code>.</p>
</html>"));
end Islanded_DataCenter;
