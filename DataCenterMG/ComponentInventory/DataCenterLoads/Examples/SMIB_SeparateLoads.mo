within DataCenterMG.ComponentInventory.DataCenterLoads.Examples;
model SMIB_SeparateLoads
  "Same case as SMIB_DataCenter, but IT, cooling and site support each on their own branch (cable, measurement bus, breaker): test one load at a time"
  extends Modelica.Icons.Example;
  import Modelica.Units.SI;
  parameter Boolean useIT = true "Connect the IT (AI-training) load"
    annotation (Evaluate=true, choices(checkBox=true), Dialog(group="Loads in service"));
  parameter Boolean useCooling = true "Connect the cooling load"
    annotation (Evaluate=true, choices(checkBox=true), Dialog(group="Loads in service"));
  parameter Boolean useSupport = true "Connect the site-support load"
    annotation (Evaluate=true, choices(checkBox=true), Dialog(group="Loads in service"));
  parameter SI.Time t_openIT = Modelica.Constants.inf "Opening time of the IT breaker (inf = stays closed)"
    annotation (Dialog(group="Breakers"));
  parameter SI.Time t_openCooling = Modelica.Constants.inf "Opening time of the cooling breaker"
    annotation (Dialog(group="Breakers"));
  parameter SI.Time t_openSupport = Modelica.Constants.inf "Opening time of the site-support breaker"
    annotation (Dialog(group="Breakers"));
  parameter Real R_cable = 0.0005 "Cable resistance from the main bus to each load bus, pu on S_b";
  parameter Real X_cable = 0.005 "Cable reactance from the main bus to each load bus, pu on S_b";

  // Same site as SMIB_DataCenter: 80 MW at compute loading, PUE 1.3, 5 % site support
  parameter SI.ActivePower P_site = 80e6;
  parameter SI.ReactivePower Q_site = 10e6;
  parameter Real PUE = 1.3;
  parameter Real f_support = 0.05;
  final parameter SI.ActivePower P_IT = P_site/PUE;
  final parameter SI.ActivePower P_sup = f_support*P_site;
  final parameter SI.ActivePower P_cool = P_site - P_IT - P_sup;

  inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60)
    annotation (Placement(transformation(extent={{-100,80},{-60,100}})));
  OpenIPSL.Electrical.Buses.InfiniteBus infiniteBus(v_0=1, angle_0=0)
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  OpenIPSL.Electrical.Buses.Bus GRID annotation (Placement(transformation(extent={{-76,-10},{-56,10}})));
  OpenIPSL.Electrical.Branches.PwLine line(R=0.001, X=0.1, G=0, B=0)
    annotation (Placement(transformation(extent={{-50,-4},{-38,4}})));
  OpenIPSL.Electrical.Buses.Bus DC(v_0=0.9857536, angle_0=-0.08114376) "Main data center bus (fault here)"
    annotation (Placement(transformation(extent={{-32,-10},{-12,10}})));
  OpenIPSL.Electrical.Events.PwFault fault(R=0, X=0.08, t1=4, t2=4.15)
    annotation (Placement(transformation(extent={{-30,-50},{-10,-30}})));

  // IT branch
  OpenIPSL.Electrical.Events.Breaker brIT(t_o=t_openIT) if useIT
    annotation (Placement(transformation(extent={{40,50},{60,70}})));
  OpenIPSL.Electrical.Branches.PwLine cableIT(R=R_cable, X=X_cable, G=0, B=0) if useIT
    annotation (Placement(transformation(extent={{4,56},{16,64}})));
  OpenIPSL.Electrical.Buses.Bus busIT if useIT annotation (Placement(transformation(extent={{14,50},{34,70}})));
  Loads.AITrainingLoad itLoad(
    P_0=P_IT, Q_0=Q_site*P_IT/P_site, v_0=0.9857536, angle_0=-0.08114376,
    a=Complex(0, 0), b=Complex(0, 0),
    f_slow=1, n_fast=10, D_slow=0.7, D_fast=0.5, P_compute=1.0, P_rest=0.6,
    T_step=0.005, t_start=1) if useIT
    annotation (Placement(transformation(extent={{70,30},{90,50}})));

  // Cooling branch
  OpenIPSL.Electrical.Events.Breaker brCooling(t_o=t_openCooling) if useCooling
    annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  OpenIPSL.Electrical.Branches.PwLine cableCooling(R=R_cable, X=X_cable, G=0, B=0) if useCooling
    annotation (Placement(transformation(extent={{4,-4},{16,4}})));
  OpenIPSL.Electrical.Buses.Bus busCooling if useCooling annotation (Placement(transformation(extent={{14,-10},{34,10}})));
  Loads.CoolingLoad coolingLoad(
    P_0=P_cool, Q_0=Q_site*P_cool/P_site, v_0=0.9857536, angle_0=-0.08114376,
    V_trip=0.7, T_hold=0.02, T_restart=2, V_reset=0.9, R_ramp=0.5) if useCooling
    annotation (Placement(transformation(extent={{70,-30},{90,-10}})));

  // Site-support branch
  OpenIPSL.Electrical.Events.Breaker brSupport(t_o=t_openSupport) if useSupport
    annotation (Placement(transformation(extent={{40,-70},{60,-50}})));
  OpenIPSL.Electrical.Branches.PwLine cableSupport(R=R_cable, X=X_cable, G=0, B=0) if useSupport
    annotation (Placement(transformation(extent={{4,-64},{16,-56}})));
  OpenIPSL.Electrical.Buses.Bus busSupport if useSupport annotation (Placement(transformation(extent={{14,-70},{34,-50}})));
  Loads.SiteSupportLoad supportLoad(
    P_0=P_sup, Q_0=Q_site*P_sup/P_site, v_0=0.9857536, angle_0=-0.08114376) if useSupport
    annotation (Placement(transformation(extent={{70,-90},{90,-70}})));
equation
  connect(infiniteBus.p, GRID.p) annotation (Line(points={{-80,0},{-66,0}}, color={0,0,255}));
  connect(GRID.p, line.p) annotation (Line(points={{-66,0},{-49.4,0}}, color={0,0,255}));
  connect(line.n, DC.p) annotation (Line(points={{-38.6,0},{-22,0}}, color={0,0,255}));
  connect(fault.p, DC.p) annotation (Line(points={{-31.6667,-40},{-22,-40},{-22,
          0}},                                                                  color={0,0,255}));

  connect(DC.p, cableIT.p) annotation (Line(points={{-22,0},{0,0},{0,60},{4.6,
          60}},                                                                       color={0,0,255}));
  connect(cableIT.n, busIT.p) annotation (Line(points={{15.4,60},{24,60}}, color={0,0,255}));
  connect(busIT.p, brIT.s) annotation (Line(points={{24,60},{40,60}}, color={0,0,255}));
  connect(brIT.r, itLoad.p) annotation (Line(points={{60,60},{80,60},{80,50}}, color={0,0,255}));

  connect(DC.p, cableCooling.p) annotation (Line(points={{-22,0},{4.6,0}},               color={0,0,255}));
  connect(cableCooling.n, busCooling.p) annotation (Line(points={{15.4,0},{24,0}}, color={0,0,255}));
  connect(busCooling.p, brCooling.s) annotation (Line(points={{24,0},{40,0}}, color={0,0,255}));
  connect(brCooling.r, coolingLoad.p) annotation (Line(points={{60,0},{80,0},{
          80,-10}},                                                                    color={0,0,255}));

  connect(DC.p, cableSupport.p) annotation (Line(points={{-22,0},{0,0},{0,-60},
          {4.6,-60}},                                                                        color={0,0,255}));
  connect(cableSupport.n, busSupport.p) annotation (Line(points={{15.4,-60},{24,
          -60}},                                                                       color={0,0,255}));
  connect(busSupport.p, brSupport.s) annotation (Line(points={{24,-60},{40,-60}}, color={0,0,255}));
  connect(brSupport.r, supportLoad.p) annotation (Line(points={{60,-60},{80,-60},
          {80,-70}},                                                                        color={0,0,255}));
  annotation (experiment(StopTime=12, Interval=0.001, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Divide-and-conquer bench suggested in the 2026-11-20 meeting. It is the same site and the same fault as
<code>SMIB_DataCenter</code>, but each part of the data center has its own branch: main bus &rarr; cable (<code>R_cable</code>, <code>X_cable</code>) &rarr; measurement bus &rarr; breaker &rarr; load, so it can be tested alone or in any combination:</p>
<ul>
<li><code>useIT</code>, <code>useCooling</code>, <code>useSupport</code> take a load out of the model entirely.</li>
<li><code>t_openIT</code>, <code>t_openCooling</code>, <code>t_openSupport</code> open a breaker during the run, so you can watch the rest of the site respond when one load is lost. The measurement bus stays live after its breaker opens; the disconnected load&rsquo;s own terminal values are then meaningless (its pin floats), and Dymola prints recoverable solver warnings for that dead pin. The run still completes, and the rest of the site is unaffected.</li>
</ul>
<p>Suggested order: support only (a plain impedance: checks the fault scenario itself) &rarr; IT only &rarr; cooling only &rarr; pairs &rarr; all three.
<code>SMIB_SupportOnly</code>, <code>SMIB_ITOnly</code> and <code>SMIB_CoolingOnly</code> are the first three.</p>
<p><b>Expected (all three loads):</b> the same story as <code>SMIB_DataCenter</code>. The main bus sags to about 0.44 pu from 4.00 to 4.15 s and is back at 0.99 pu straight after clearing.
The cooling drops out at about 4.02 s, restarts at about 6.17 s and is fully back by about 8.2 s (<code>coolingLoad.kConnected</code>); the IT load keeps pulsing throughout.
Remember that below 0.7 pu (PQBRAK) the PSS/E constant-power loads follow their low-voltage characteristic, so the power they draw during the sag is not the pre-fault power.</p>
</html>"));
end SMIB_SeparateLoads;
