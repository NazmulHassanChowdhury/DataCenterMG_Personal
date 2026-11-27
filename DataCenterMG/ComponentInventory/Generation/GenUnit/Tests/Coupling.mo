within DataCenterMG.ComponentInventory.Generation.GenUnit.Tests;
package Coupling "GeneratorShaftCoupling: multi-mass GENROU against lumped GENROU in the OpenIPSL SMIB"
  extends Modelica.Icons.ExamplesPackage;

  model SMIB_LumpedMass "Reference: GENROU with all six FBM inertias lumped (H = 2.894 s), constant PMECH and EFD"
    extends OpenIPSL.Tests.BaseClasses.SMIB;
    parameter DataCenterMG.ComponentInventory.Generation.Examples.Data.FBMData d;
    OpenIPSL.Electrical.Machines.PSSE.GENROU gen(
      Tpd0=5,
      Tppd0=0.07,
      Tpq0=0.9,
      Tppq0=0.09,
      D=0,
      Xd=1.84,
      Xq=1.75,
      Xpd=0.41,
      Xpq=0.6,
      Xppd=0.2,
      Xl=0.12,
      S10=0.11,
      S12=0.39,
      Xppq=0.2,
      R_a=0,
      Xpp=0.2,
      H=sum(d.Hturb) + d.Hgen + d.Hexc, M_b=100e6,
      P_0=40000000,
      Q_0=5416582,
      v_0=1,
      angle_0=0.070492225331847)
      annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));

  equation
    connect(gen.PMECH, gen.PMECH0) annotation (Line(points={{-72,6},{-80,6},{-80,20},
            {-40,20},{-40,5},{-49,5}}, color={0,0,127}));
    connect(gen.EFD0, gen.EFD) annotation (Line(points={{-49,-5},{-40,-5},{-40,-20},
            {-80,-20},{-80,-6},{-72,-6}}, color={0,0,127}));
    connect(gen.p, GEN1.p)
      annotation (Line(points={{-50,0},{-30,0}}, color={0,0,255}));
    annotation (experiment(StopTime=5, Interval=0.0005), Documentation(info="<html>
<p>GENROU with all six masses lumped, SMIB, fault 2.00 to 2.15 s</p>
<p>Solid fault at bus FAULT from 2.00 to 2.15 s (from the OpenIPSL SMIB base, fn = 50 Hz).</p>
<p><b>Expected:</b> flat until 2 s (Te = PELEC = 0.400 pu). Linearized: electromechanical mode <b>1.22 Hz</b> (&sigma; = &minus;0.92 1/s), no torsional modes. During the fault Te falls to 0.086 pu; after clearing it peaks at 0.76 pu.</p>
<p>The OpenIPSL SMIB base itself drifts by about 1e-4 pu before the fault; that is not from this model.</p>
</html>"));
  end SMIB_LumpedMass;

  model SMIB_MultiMassShaft "FBM turbine and exciter shafts around a GENROU with H = Hgen, through the one-block MultiMassShaft"
    extends OpenIPSL.Tests.BaseClasses.SMIB;
    parameter DataCenterMG.ComponentInventory.Generation.Examples.Data.FBMData d;
    OpenIPSL.Electrical.Machines.PSSE.GENROU gen(
      Tpd0=5,
      Tppd0=0.07,
      Tpq0=0.9,
      Tppq0=0.09,
      D=0,
      Xd=1.84,
      Xq=1.75,
      Xpd=0.41,
      Xpq=0.6,
      Xppd=0.2,
      Xl=0.12,
      S10=0.11,
      S12=0.39,
      Xppq=0.2,
      R_a=0,
      Xpp=0.2,
      H=d.Hgen,
      M_b=100e6,
      P_0=40000000,
      Q_0=5416582,
      v_0=1,
      angle_0=0.070492225331847)
      annotation (Placement(transformation(extent={{-46,36},{-26,56}})));
    MultiMassShaft shaft(
      M_b=gen.M_b,
      Hturb=d.Hturb,
      Kturb=d.Kturb,
      F=d.F,
      Hexc=d.Hexc,
      Kexc=d.Kexc)
      annotation (Placement(transformation(extent={{-76,36},{-56,56}})));
  equation
    connect(shaft.PMECH_GEN, gen.PMECH) annotation (Line(points={{-55,52},{-48,52}},                     color={0,0,127}));
    connect(gen.p, GEN1.p) annotation (Line(points={{-26,46},{-14,46},{-14,16},{-40,
            16},{-40,0},{-30,0}}, color={0,0,255}));
    connect(gen.EFD0, gen.EFD) annotation (Line(points={{-25,41},{-22,41},{-22,30},
            {-52,30},{-52,40},{-48,40}}, color={0,0,127}));
    connect(shaft.PMECH_TURB, gen.PMECH0) annotation (Line(points={{-78,52},{-86,52},
            {-86,66},{-20,66},{-20,51},{-25,51}}, color={0,0,127}));
    connect(gen.SPEED, shaft.SPEED) annotation (Line(points={{-25,53},{-16,53},{-16,
            70},{-90,70},{-90,46},{-78,46}}, color={0,0,127}));
    connect(gen.ANGLE, shaft.ANGLE) annotation (Line(points={{-25,55},{-12,55},{-12,
            74},{-94,74},{-94,40},{-78,40}}, color={0,0,127}));
    annotation (experiment(StopTime=5, Interval=0.0005), Documentation(info="<html>
<p><b>Expected:</b> the same steady state as SMIB_LumpedMass (Te = 0.400 pu) with <b>shaftTurbine.T_pu = 0.120, 0.224, 0.312, 0.400 pu</b>. <b>Linearized</b>: electromechanical mode 1.21 Hz (lumped: 1.22 Hz) plus <b>torsional modes 14.42, 18.46, 23.34, 29.50, 43.32 Hz </b>(the FBM modes scaled by about &radic;(50/60), since this network runs at 50 Hz). Te during the fault is the same as the lumped model (0.086&ndash;0.400 pu); the LPB&ndash;GEN torque peaks at 0.99 pu after clearing.</p>
</html>"));
  end SMIB_MultiMassShaft;
end Coupling;
