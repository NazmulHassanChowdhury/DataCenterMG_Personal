within DataCenterMG.ComponentInventory.Generation.Test;
model IEEE_SSR_FBM
  "Implementation of the IEEE First Benchmark Model for the Computer Simulation of Subsynchronous Resonance."
  extends Modelica.Icons.Example;
  inner OpenIPSL.Electrical.SystemBase SysData(S_b=500000, fn=60) "Must add this line in all models";

  GenUnit.GenUnit_splitshaft        genUnit(
    M_b=892400000,
    Tpd0=4.3,
    Tppd0=0.032,
    Tppq0=0.05,
    H=0.858670,
    D=0,
    Xd=1.79,
    Xq=1.71,
    Xpd=0.169,
    Xppd=0.135,
    Xppq=0.2,
    Xl=0.13,
    R_a=0,
    Xpq=0.228,
    Tpq0=0.05,
    Xpp=0.2,
    v_0=1,
    angle_0=0) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=0,
        origin={-90,0})));
  OpenIPSL.Electrical.Buses.Bus bus(V_b=500000)    annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={-40,0})));
  OpenIPSL.Electrical.Buses.Bus bus2(V_b=500000) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={40,0})));
  OpenIPSL.Electrical.Branches.PwLine pwLine1(
    R=0.02,
    X=0.5,
    G=0,
    B=0)                                      annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={-20,0})));
  OpenIPSL.Electrical.Branches.PwLine pwLine3(R=0.0014,
    X=0.06,
    G=0,
    B=0)                                      annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={60,0})));
  OpenIPSL.Electrical.Branches.PSAT.TwoWindingTransformer
    twoWindingTransformer1(
    V_b=26000,
    Vn=539000,
    rT=0.00792,
    xT=0.14) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=0,
        origin={-60,0})));
  OpenIPSL.Electrical.Branches.PwLine pwLine2(
    R=0,
    X=-0.371,
    G=0,
    B=0)                                      annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={20,0})));
  OpenIPSL.Electrical.Machines.PSSE.GENCLS gENCLS(M_b=10000000000, H=1000000)
    annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={90,0})));
  OpenIPSL.Electrical.Events.PwFault pwFault(
    R=Modelica.Constants.small,
    X=0.04,
    t1=2.01,
    t2=2.075)
            annotation (Placement(transformation(extent={{-6,-6},{6,6}},
        rotation=270,
        origin={40,-44})));
  inner OpenIPSL.Electrical.SystemBase SysData1(S_b=100000000, fn=60)
    annotation (Placement(transformation(extent={{26,74},{100,100}})));
equation
  connect(bus2.p, pwLine3.n) annotation (Line(points={{40,0},{51,0}},
                                                 color={0,0,255}));
  connect(pwLine1.n, bus.p)
    annotation (Line(points={{-29,0},{-40,0}},        color={0,0,255}));
  connect(genUnit.pwPin, twoWindingTransformer1.p)
    annotation (Line(points={{-79,0},{-71,0}},               color={0,0,255}));
  connect(twoWindingTransformer1.n, bus.p) annotation (Line(points={{-49,0},{
          -40,0}},                                 color={0,0,255}));
  connect(pwLine2.p, bus2.p)
    annotation (Line(points={{29,0},{40,0}},   color={0,0,255}));
  connect(pwLine2.n, pwLine1.p)
    annotation (Line(points={{11,0},{-11,0}},
                                            color={0,0,255}));
  connect(gENCLS.p, pwLine3.p)
    annotation (Line(points={{80,0},{69,0}},   color={0,0,255}));
  connect(pwFault.p, bus2.p)
    annotation (Line(points={{40,-37},{40,0}}, color={0,0,255}));
  annotation (
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    experiment(
      StopTime=0.5,
      Interval=0.0004,
      __Dymola_Algorithm="Dassl"));
end IEEE_SSR_FBM;
