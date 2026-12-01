within DataCenterMG.ComponentInventory.Generation.Examples.StepByStepTests;
partial model FBM_Case1T_Base
  "FBM Fig. 1 network, generator, v3 shafts through GeneratorShaftCoupling, GGOV1, optional IEEET1"
  extends Modelica.Icons.Example;
  parameter DataCenterMG.ComponentInventory.Generation.Examples.Data.FBMData d;
  parameter DataCenterMG.ComponentInventory.Generation.Examples.Data.CaseOneTPowerFlow pf;
  parameter Boolean useExciter=false "IEEET1 (true) or constant field voltage (false, FBM assumption)"
    annotation (Evaluate=true, choices(checkBox=true));
  parameter Real tf=1.0 "Fault application time, s";
  inner OpenIPSL.Electrical.SystemBase SysData(S_b=d.M_b, fn=60)
    annotation (Placement(transformation(extent={{132,60},{172,80}})));
  replaceable OpenIPSL.Electrical.Machines.PSSE.GENROU gen
    constrainedby OpenIPSL.Electrical.Machines.PSSE.GENROU(
    M_b=d.M_b, P_0=d.Po*d.M_b, Q_0=pf.Qo*d.M_b, v_0=pf.vt0, angle_0=pf.at0,
    Tpd0=d.Tpd0, Tppd0=d.Tppd0, Tpq0=d.Tpq0, Tppq0=d.Tppq0,
    H=d.Hgen, D=0, Xd=d.Xd, Xq=d.Xq, Xpd=d.Xpd, Xpq=d.Xpq,
    Xppd=d.Xppd, Xppq=d.Xppd, Xl=d.Xl, S10=0, S12=0, R_a=0)
    "GENROU needs X''d = X''q, so X''q = 0.135 instead of the FBM 0.200"
    annotation (Placement(transformation(extent={{-76,-10},{-56,10}})));
  replaceable OpenIPSL.Electrical.Controls.PSSE.TG.GGOV1 governor(
    Rselect=1, Flag=0, R=0.05, T_pelec=1, maxerr=0.05, minerr=-0.05,
    Kpgov=0, Kigov=0, Kdgov=0, Tdgov=1, Vmax=1, Vmin=0, Tact=0.5,
    Kturb=1, Wfnl=0, Tb=0.1, Tc=0, Teng=0, Tfload=3, Kpload=0, Kiload=0, Ldref=1,
    Dm=0, Ropen=99, Rclose=-99, Kimw=0, Aset=99, Ka=10, Ta=0.1, Trate=0, db=0,
    Tsa=4, Tsb=5, Rup=99, Rdown=-99, DELT=0.0005)
    constrainedby OpenIPSL.Electrical.Controls.PSSE.TG.GGOV1
    "Default: frozen (PMECH constant, as the FBM assumes)"
    annotation (Placement(transformation(extent={{-152,48},{-132,68}})));
  GenUnit.PowerToStageTorque stage(F=d.F, M_b=d.M_b)
    annotation (Placement(transformation(extent={{-120,48},{-100,68}})));
  SHAF25.Shaft_Scalable shaftTurbine(
    N=4,
    M_b=d.M_b,
    H=d.Hturb,
    K=d.Kturb,
    useTorqueInputs=true) "HP, IP, LPA, LPB"
    annotation (Placement(transformation(extent={{-140,16},{-120,36}})));
  SHAF25.Shaft_Scalable shaftExciter(
    N=1,
    M_b=d.M_b,
    H={d.Hexc},
    K={d.Kexc}) "EXC"
    annotation (Placement(transformation(extent={{-80,16},{-100,36}})));
  GenUnit.GeneratorShaftCoupling coupling(M_b=d.M_b)
    annotation (Placement(transformation(extent={{-120,-4},{-100,16}})));
  OpenIPSL.Electrical.Controls.PSSE.ES.IEEET1 exciter(
    T_R=0.02, K_A=40, T_A=0.04, V_RMAX=7.3, V_RMIN=-7.3, K_E=1, T_E=0.8,
    K_F=0.03, T_F=1, E_1=2.4, S_EE_1=0.03, E_2=5, S_EE_2=0.5) if useExciter
    "Generic IEEET1 data (not part of the FBM)"
    annotation (Placement(transformation(extent={{-120,-60},{-100,-40}})));
  Modelica.Blocks.Sources.Constant zero(k=0) if useExciter
    annotation (Placement(transformation(extent={{-154,-76},{-140,-62}})));
  OpenIPSL.Electrical.Buses.Bus busG(v_0=pf.vt0, angle_0=pf.at0)
    annotation (Placement(transformation(extent={{-28,-10},{-8,10}})));
  OpenIPSL.Electrical.Branches.PwLine transformer(R=0, X=d.XT, G=0, B=0)
    annotation (Placement(transformation(extent={{-2,-6},{10,6}})));
  OpenIPSL.Electrical.Buses.Bus busA(v_0=pf.vA0, angle_0=pf.aA0)
    annotation (Placement(transformation(extent={{16,-10},{36,10}})));
  OpenIPSL.Electrical.Branches.PwLine line(R=d.RL, X=d.XL, G=0, B=0)
    annotation (Placement(transformation(extent={{42,-6},{54,6}})));
  OpenIPSL.Electrical.Branches.PwLine seriesCap(R=0, X=-d.XC, G=0, B=0) "Series capacitor as -jXc (60 Hz only)"
    annotation (Placement(transformation(extent={{60,-6},{72,6}})));
  OpenIPSL.Electrical.Buses.Bus busB(v_0=pf.vB0, angle_0=pf.aB0)
    annotation (Placement(transformation(extent={{78,-10},{98,10}})));
  OpenIPSL.Electrical.Branches.PwLine system(R=0, X=d.XSYS, G=0, B=0)
    annotation (Placement(transformation(extent={{104,-6},{116,6}})));
  OpenIPSL.Electrical.Buses.Bus busInf(v_0=1, angle_0=0)
    annotation (Placement(transformation(extent={{122,-10},{142,10}})));
  OpenIPSL.Electrical.Buses.InfiniteBus infiniteBus(v_0=1, angle_0=0, P_0=pf.Pinf*d.M_b, Q_0=pf.Qinf*d.M_b)
    annotation (Placement(transformation(extent={{172,-10},{152,10}})));
  OpenIPSL.Electrical.Events.PwFault fault(R=1e-6, X=d.XF, t1=tf, t2=tf + d.tFault) "Three-phase fault at bus B"
    annotation (Placement(transformation(extent={{102,-46},{122,-26}})));
equation
  // network
  connect(gen.p, busG.p) annotation (Line(points={{-56,0},{-18,0}}, color={0,0,255}));
  connect(busG.p, transformer.p) annotation (Line(points={{-18,0},{-1.4,0}},  color={0,0,255}));
  connect(transformer.n, busA.p) annotation (Line(points={{9.4,0},{26,0}},    color={0,0,255}));
  connect(busA.p, line.p) annotation (Line(points={{26,0},{42.6,0}}, color={0,0,255}));
  connect(line.n, seriesCap.p) annotation (Line(points={{53.4,0},{60.6,0}}, color={0,0,255}));
  connect(seriesCap.n, busB.p) annotation (Line(points={{71.4,0},{88,0}}, color={0,0,255}));
  connect(busB.p, system.p) annotation (Line(points={{88,0},{104.6,0}},color={0,0,255}));
  connect(system.n, busInf.p) annotation (Line(points={{115.4,0},{132,0}},
                                                                         color={0,0,255}));
  connect(busInf.p, infiniteBus.p) annotation (Line(points={{132,0},{152,0}},color={0,0,255}));
  connect(fault.p, busB.p) annotation (Line(points={{100.333,-36},{88,-36},{88,
          0}},                                                                      color={0,0,255}));
  // governor -> stage torques -> turbine shaft -> coupling -> generator
  connect(gen.SPEED, governor.SPEED) annotation (Line(points={{-55,7},{-44,7},{
          -44,84},{-168,84},{-168,64},{-150,64}},                                                                      color={0,0,127}));
  connect(gen.PELEC, governor.PELEC) annotation (Line(points={{-55,3},{-40,3},{
          -40,90},{-176,90},{-176,52},{-150,52}},                                                                      color={0,0,127}));
  connect(governor.PMECH, stage.PMECH) annotation (Line(points={{-131,58},{-122,
          58}},                                                                       color={0,0,127}));
  connect(stage.tau, shaftTurbine.tau) annotation (Line(points={{-99,58},{-92,
          58},{-92,40},{-130,40},{-130,34}},                                                    color={0,0,127}));
  connect(shaftTurbine.flange_b, coupling.flange) annotation (Line(points={{-120,26},
          {-110,26},{-110,16}}));
  connect(shaftExciter.flange_b, coupling.flange) annotation (Line(points={{-100,26},
          {-110,26},{-110,16}}));
  connect(gen.SPEED, coupling.SPEED) annotation (Line(points={{-55,7},{-44,7},{
          -44,84},{-168,84},{-168,10},{-122,10}},                                                                      color={0,0,127}));
  connect(gen.ANGLE, coupling.ANGLE) annotation (Line(points={{-55,9},{-48,9},{
          -48,78},{-162,78},{-162,2},{-122,2}},                                                                          color={0,0,127}));
  connect(coupling.PMECH, gen.PMECH) annotation (Line(points={{-99,6},{-78,6}},                       color={0,0,127}));
  // field
  if useExciter then
    connect(gen.ETERM, exciter.ECOMP) annotation (Line(points={{-55,-3},{-40,-3},
            {-40,-34},{-144,-34},{-144,-50},{-121,-50}},                                                                      color={0,0,127}));
    connect(gen.EFD0, exciter.EFD0) annotation (Line(points={{-55,-5},{-44,-5},
            {-44,-18},{-150,-18},{-150,-54},{-121,-54}},                                                                    color={0,0,127}));
    connect(gen.XADIFD, exciter.XADIFD) annotation (Line(points={{-55,-9},{-48,
            -9},{-48,-68},{-102,-68},{-102,-61}},                                                                    color={0,0,127}));
    connect(zero.y, exciter.VOTHSG) annotation (Line(points={{-139.3,-69},{-128,
            -69},{-128,-46},{-121,-46}},                                                                     color={0,0,127}));
    connect(zero.y, exciter.VOEL) annotation (Line(points={{-139.3,-69},{-110,
            -69},{-110,-61}},                                                                   color={0,0,127}));
    connect(zero.y, exciter.VUEL) annotation (Line(points={{-139.3,-69},{-114,
            -69},{-114,-61}},                                                                   color={0,0,127}));
  else
    connect(gen.EFD0, gen.EFD) annotation (Line(points={{-55,-5},{-44,-5},{-44,
            -18},{-88,-18},{-88,-6},{-78,-6}},                                                                       color={0,0,127}));
  end if;
  connect(gen.EFD, exciter.EFD) annotation (Line(points={{-78,-6},{-88,-6},{-88,
          -50},{-99,-50}}, color={0,0,127}));
  annotation (Diagram(coordinateSystem(extent={{-180,-100},{180,100}}), graphics={
        Text(extent={{24,36},{150,24}},
          textString="IEEE FBM network",
          textColor={0,0,0})}),
    experiment(StopTime=3, Interval=0.0002, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>The FBM is a standard IEEE test case from 1977: one 892.4 MVA steam unit (Navajo plant data) with a six-mass shaft, feeding a long line with a series capacitor.</p>
</html>"));
end FBM_Case1T_Base;
