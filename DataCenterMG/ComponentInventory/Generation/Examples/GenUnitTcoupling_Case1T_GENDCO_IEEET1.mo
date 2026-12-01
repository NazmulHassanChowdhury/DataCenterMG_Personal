within DataCenterMG.ComponentInventory.Generation.Examples;
model GenUnitTcoupling_Case1T_GENDCO_IEEET1
  "Full unit with the physical two-ended generator coupling (GenUnitTcoupling): must match GenUnit_Case1T_GENDCO_IEEET1 for a rigid rotor"
  extends FBM_Case1T_Network;
  GenUnit.GenUnitTcoupling unit(
    M_b=d.M_b,
    P_0=d.Po*d.M_b,
    Q_0=pf.Qo*d.M_b,
    v_0=pf.vt0,
    angle_0=pf.at0,
    useExciter=true,
    machine(
      Xext=d.XT + d.XL - d.XC + d.XSYS,
      Tpd0=d.Tpd0,
      Tppd0=d.Tppd0,
      Tpq0=d.Tpq0,
      Tppq0=d.Tppq0,
      H=d.Hgen,
      D=0,
      Xd=d.Xd,
      Xq=d.Xq,
      Xpd=d.Xpd,
      Xpq=d.Xpq,
      Xppd=d.Xppd,
      Xppq=d.Xppd,
      Xl=d.Xl,
      S10=0,
      S12=0,
      R_a=0),
    exciter(
      T_R=0.02,
      K_A=40,
      T_A=0.04,
      V_RMAX=7.3,
      V_RMIN=-7.3,
      K_E=1,
      T_E=0.8,
      K_F=0.03,
      T_F=1,
      E_1=2.4,
      S_EE_1=0.03,
      E_2=5,
      S_EE_2=0.5),
    governor(
      Rselect=1,
      Flag=0,
      R=0.05,
      T_pelec=1,
      maxerr=0.05,
      minerr=-0.05,
      Kpgov=0,
      Kigov=0,
      Kdgov=0,
      Tdgov=1,
      Vmax=1,
      Vmin=0,
      Tact=0.5,
      Kturb=1,
      Wfnl=0,
      Tb=0.1,
      Tc=0,
      Teng=0,
      Tfload=3,
      Kpload=0,
      Kiload=0,
      Ldref=1,
      Dm=0,
      Ropen=99,
      Rclose=-99,
      Kimw=0,
      Aset=99,
      Ka=10,
      Ta=0.1,
      Trate=0,
      db=0,
      Tsa=4,
      Tsb=5,
      Rup=99,
      Rdown=-99,
      DELT=0.0005),
    shaft(
      Hturb=d.Hturb,
      Kturb=d.Kturb,
      F=d.F,
      Hexc=d.Hexc,
      Kexc=d.Kexc))
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}})));
equation
  connect(unit.pwPin, busG.p) annotation (Line(points={{-89,0},{-80,0}}, color={0,0,255}));
  annotation (experiment(StopTime=3, Interval=0.0002, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>FBM case 1-T with <code>GenUnitTcoupling</code>: GENDCO without swing equation, the generator rotor as one mass with two shaft ends between the turbine and the exciter (<code>GenUnit.GeneratorRotor</code>).</p>
<p><b>Expected:</b> identical to <code>GenUnit_Case1T_GENDCO_IEEET1</code> (PMECH coupling), because a rigid rotor has the same angle at both ends: modes 1.92, 15.86, 20.22, 25.59, 32.35, 47.46 Hz and the DC-offset mode 59.77 Hz;
Te &minus;0.71 to 2.02 pu during the fault; peak LPB&ndash;GEN 2.01 pu, GEN&ndash;EXC 0.088 pu.</p>
<p>Plot <code>unit.shaft.T_turb[1:4]</code>, <code>unit.shaft.T_exc</code>, <code>unit.machine.Te</code>; mode shapes from <code>unit.shaft.PHI</code>.</p></html>"));
end GenUnitTcoupling_Case1T_GENDCO_IEEET1;
