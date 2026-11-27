within DataCenterMG.ComponentInventory.Generation.Examples;
partial model FBM_Case1T_Network "FBM Fig. 1 network with the case 1-T power flow; a generating unit connects to busG"
  extends Modelica.Icons.Example;
  parameter DataCenterMG.ComponentInventory.Generation.Examples.Data.FBMData d;
  parameter DataCenterMG.ComponentInventory.Generation.Examples.Data.CaseOneTPowerFlow pf;
  parameter Real tf=1.0 "Fault application time, s";
  inner OpenIPSL.Electrical.SystemBase SysData(S_b=d.M_b, fn=60)
    annotation (Placement(transformation(extent={{78,38},{118,58}})));
  OpenIPSL.Electrical.Buses.Bus busG(v_0=pf.vt0, angle_0=pf.at0)
    annotation (Placement(transformation(extent={{-90,-10},{-70,10}})));
  OpenIPSL.Electrical.Branches.PwLine transformer(R=0, X=d.XT, G=0, B=0)
    annotation (Placement(transformation(extent={{-64,-6},{-52,6}})));
  OpenIPSL.Electrical.Buses.Bus busA(v_0=pf.vA0, angle_0=pf.aA0)
    annotation (Placement(transformation(extent={{-46,-10},{-26,10}})));
  OpenIPSL.Electrical.Branches.PwLine line(R=d.RL, X=d.XL, G=0, B=0)
    annotation (Placement(transformation(extent={{-20,-6},{-8,6}})));
  OpenIPSL.Electrical.Branches.PwLine seriesCap(R=0, X=-d.XC, G=0, B=0)
    annotation (Placement(transformation(extent={{-2,-6},{10,6}})));
  OpenIPSL.Electrical.Buses.Bus busB(v_0=pf.vB0, angle_0=pf.aB0)
    annotation (Placement(transformation(extent={{16,-10},{36,10}})));
  OpenIPSL.Electrical.Branches.PwLine system(R=0, X=d.XSYS, G=0, B=0)
    annotation (Placement(transformation(extent={{42,-6},{54,6}})));
  OpenIPSL.Electrical.Buses.Bus busInf(v_0=1, angle_0=0)
    annotation (Placement(transformation(extent={{60,-10},{80,10}})));
  OpenIPSL.Electrical.Buses.InfiniteBus infiniteBus(v_0=1, angle_0=0, P_0=pf.Pinf*d.M_b, Q_0=pf.Qinf*d.M_b)
    annotation (Placement(transformation(extent={{110,-10},{90,10}})));
  OpenIPSL.Electrical.Events.PwFault fault(R=1e-6, X=d.XF, t1=tf, t2=tf + d.tFault)
    annotation (Placement(transformation(extent={{40,-46},{60,-26}})));
equation
  connect(busG.p, transformer.p) annotation (Line(points={{-80,0},{-63.4,0}}, color={0,0,255}));
  connect(transformer.n, busA.p) annotation (Line(points={{-52.6,0},{-36,0}}, color={0,0,255}));
  connect(busA.p, line.p) annotation (Line(points={{-36,0},{-19.4,0}},
                                                                     color={0,0,255}));
  connect(line.n, seriesCap.p) annotation (Line(points={{-8.6,0},{-1.4,0}}, color={0,0,255}));
  connect(seriesCap.n, busB.p) annotation (Line(points={{9.4,0},{26,0}},  color={0,0,255}));
  connect(busB.p, system.p) annotation (Line(points={{26,0},{42.6,0}}, color={0,0,255}));
  connect(system.n, busInf.p) annotation (Line(points={{53.4,0},{70,0}}, color={0,0,255}));
  connect(busInf.p, infiniteBus.p) annotation (Line(points={{70,0},{90,0}},  color={0,0,255}));
  connect(fault.p, busB.p) annotation (Line(points={{38.3333,-36},{26,-36},{26,
          0}},                                                                      color={0,0,255}));
  annotation (Diagram(coordinateSystem(extent={{-120,-60},{120,60}})),
    experiment(StopTime=3, Interval=0.0002, Tolerance=1e-06, __Dymola_Algorithm="Dassl"));
end FBM_Case1T_Network;
