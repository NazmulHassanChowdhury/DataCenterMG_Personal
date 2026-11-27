within DataCenterMG.ComponentInventory.Generation.Examples;
model GenUnit_Case1T_GENROU_ConstEFD
  "FBM replica built from one GenUnit block: must match Case1T_GENROU_ConstEFD_Frozen exactly"
  extends FBM_Case1T_Network;
  GenUnit.GenUnit unit(
    M_b=d.M_b,
    P_0=d.Po*d.M_b,
    Q_0=pf.Qo*d.M_b,
    v_0=pf.vt0,
    angle_0=pf.at0,
    useExciter=false,
    machine(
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
  annotation (Documentation(info="<html>
<p><b>Expected:</b> identical to <code>Case1T_GENROU_ConstEFD_Frozen</code>: section torques 0.270, 0.504, 0.702, 0.900 pu at start;
modes 1.92, 15.85, 20.22, 25.58, 32.33, 47.46 Hz; peak LPB&ndash;GEN 1.49 pu, GEN&ndash;EXC 0.056 pu (<code>unit.shaft.T_turb[4]</code>, <code>unit.shaft.T_exc</code>).</p></html>"));
end GenUnit_Case1T_GENROU_ConstEFD;
