within DataCenterMG.ComponentInventory.Generation.Examples.StepByStepTests;
model Case1T_GENROU_ConstEFD_Active
  "As above with an active GGOV1 (generic settings, not from the FBM)"
  extends StepByStepTests.FBM_Case1T_Base(redeclare
      OpenIPSL.Electrical.Controls.PSSE.TG.GGOV1 governor(
      Rselect=1,
      Flag=0,
      R=0.05,
      T_pelec=0.05,
      maxerr=0.05,
      minerr=-0.05,
      Kpgov=10,
      Kigov=2,
      Kdgov=0,
      Tdgov=1,
      Vmax=1,
      Vmin=0,
      Tact=0.5,
      Kturb=1,
      Wfnl=0,
      Tb=0.3,
      Tc=0,
      Teng=0,
      Tfload=3,
      Kpload=0,
      Kiload=0,
      Ldref=1,
      Dm=0,
      Ropen=0.1,
      Rclose=-0.1,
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
      DELT=0.0005));
  annotation (experiment(StopTime=20, Interval=0.001, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p><b>Expected:</b> same start as the frozen case. After the fault PMECH dips to 0.878 pu and returns to 0.900 pu (0.8996 at 20 s). Shaft torque peaks are within 1 % of the frozen case.</p></html>"));
end Case1T_GENROU_ConstEFD_Active;
