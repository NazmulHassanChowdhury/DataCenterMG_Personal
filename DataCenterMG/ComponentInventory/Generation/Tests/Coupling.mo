within DataCenterMG.ComponentInventory.Generation.GenUnit.Tests;
package Coupling "GeneratorShaftCoupling: multi-mass GENROU against lumped GENROU in the OpenIPSL SMIB"
  extends Modelica.Icons.ExamplesPackage;

  model SMIB_LumpedMass "Reference: GENROU with all six FBM inertias lumped (H = 2.894 s), constant PMECH and EFD"
    extends OpenIPSL.Tests.BaseClasses.SMIB;
    parameter DataCenterMG.ComponentInventory.Generation.Examples.Data.FBMData d;
    OpenIPSL.Electrical.Machines.PSSE.GENROU gen(Tpd0=5, Tppd0=0.07, Tpq0=0.9, Tppq0=0.09, D=0,
      Xd=1.84, Xq=1.75, Xpd=0.41, Xpq=0.6, Xppd=0.2, Xl=0.12, S10=0.11, S12=0.39,
      Xppq=0.2, R_a=0, Xpp=0.2, H=sum(d.Hturb) + d.Hgen + d.Hexc, M_b=100e6,
      P_0=40000000, Q_0=5416582, v_0=1, angle_0=0.0706207825769)
      annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));

  equation
    connect(gen.p, GEN1.p) annotation (Line(points={{-50,0},{-30,0}}, color={0,0,255}));
    connect(gen.PMECH, gen.PMECH0) annotation (Line(points={{-72,6},{-80,6},{-80,20},
            {-40,20},{-40,5},{-49,5}}, color={0,0,127}));
    connect(gen.EFD0, gen.EFD) annotation (Line(points={{-49,-5},{-40,-5},{-40,-20},
            {-80,-20},{-80,-6},{-72,-6}}, color={0,0,127}));
    annotation (experiment(StopTime=5, Interval=0.0005), Documentation(info="<html>
<p>OpenIPSL SMIB base (fn = 50 Hz), solid three-phase fault at bus FAULT from 2.00 to 2.15 s. Results checked in OpenModelica 1.27.2 with OpenIPSL 3.1.0.</p>
<p><b>What it tests:</b> the reference case. GENROU carries all six FBM inertias lumped into one mass (H = 2.894 s); no shaft, so no torsional modes.</p>
<p><b>Plot:</b> <code>gen.Te</code>, <code>gen.SPEED</code>.</p>
<p><b>Expected:</b> flat until 2 s (Te = PELEC = 0.400 pu). Te drops to 0.086&ndash;0.102 pu during the fault and swings between 0.13 and 0.76 pu after clearing.
Linearized: one electromechanical mode, <b>1.22 Hz</b> (&sigma; = &minus;0.92 1/s).</p>
<p>angle_0 = 0.0706207825769 rad is the solved steady-state angle of bus GEN1 in this SMIB (the value 0.070492225 used in OpenIPSL tests is 1.3e-4 rad off and causes a 1e-4 pu drift before the fault). With it the start is flat to 1e-9 pu.</p></html>"));
  end SMIB_LumpedMass;

  model SMIB_MultiMass "Same machine with H = Hgen only, FBM turbine and exciter shafts through GeneratorShaftCoupling"
    extends OpenIPSL.Tests.BaseClasses.SMIB;
    parameter DataCenterMG.ComponentInventory.Generation.Examples.Data.FBMData d;
    OpenIPSL.Electrical.Machines.PSSE.GENROU gen(Tpd0=5, Tppd0=0.07, Tpq0=0.9, Tppq0=0.09, D=0,
      Xd=1.84, Xq=1.75, Xpd=0.41, Xpq=0.6, Xppd=0.2, Xl=0.12, S10=0.11, S12=0.39,
      Xppq=0.2, R_a=0, Xpp=0.2, H=d.Hgen, M_b=100e6,
      P_0=40000000, Q_0=5416582, v_0=1, angle_0=0.0706207825769)
      annotation (Placement(transformation(extent={{-62,-10},{-42,10}})));
    PowerToStageTorque stage(F=d.F, M_b=gen.M_b)
      annotation (Placement(transformation(extent={{-90,50},{-70,70}})));
    SHAF25.Shaft_Scalable shaftTurbine(
      N=4,
      M_b=gen.M_b,
      H=d.Hturb,
      K=d.Kturb,
      useTorqueInputs=true)
      annotation (Placement(transformation(extent={{-90,24},{-70,44}})));
    SHAF25.Shaft_Scalable shaftExciter(
      N=1,
      M_b=gen.M_b,
      H={d.Hexc},
      K={d.Kexc})
      annotation (Placement(transformation(extent={{-40,24},{-60,44}})));
    GeneratorShaftCoupling coupling(M_b=gen.M_b)
      annotation (Placement(transformation(extent={{-90,-4},{-70,16}})));
  equation
    connect(stage.tau, shaftTurbine.tau) annotation (Line(points={{-69,60},{-64,60},
            {-64,46},{-80,46},{-80,42}},                                                          color={0,0,127}));
    connect(shaftTurbine.flange_b, coupling.flange) annotation (Line(points={{-70,34},
            {-64,34},{-64,20},{-80,20},{-80,16}}));
    connect(shaftExciter.flange_b, coupling.flange) annotation (Line(points={{-60,34},
            {-64,34},{-64,20},{-80,20},{-80,16}}));
    connect(gen.SPEED, coupling.SPEED) annotation (Line(points={{-41,7},{-34,7},{-34,
            -26},{-98,-26},{-98,10},{-92,10}},                                                                         color={0,0,127}));
    connect(gen.ANGLE, coupling.ANGLE) annotation (Line(points={{-41,9},{-36,9},{-36,
            -20},{-96,-20},{-96,2},{-92,2}},                                                                                 color={0,0,127}));
    connect(coupling.PMECH, gen.PMECH) annotation (Line(points={{-69,6},{-64,6}},                     color={0,0,127}));
    connect(gen.p, GEN1.p)
      annotation (Line(points={{-42,0},{-30,0}}, color={0,0,255}));
    connect(gen.EFD0, gen.EFD) annotation (Line(points={{-41,-5},{-38,-5},{-38,-16},
            {-68,-16},{-68,-6},{-64,-6}}, color={0,0,127}));
    connect(gen.PMECH0, stage.PMECH) annotation (Line(points={{-41,5},{-32,5},{-32,
            74},{-96,74},{-96,60},{-92,60}}, color={0,0,127}));
    annotation (experiment(StopTime=5, Interval=0.0005), Documentation(info="<html>
<p>OpenIPSL SMIB base (fn = 50 Hz), solid three-phase fault at bus FAULT from 2.00 to 2.15 s. Results checked in OpenModelica 1.27.2 with OpenIPSL 3.1.0.</p>
<p><b>What it tests:</b> the same machine with H = Hgen only; the FBM turbine shaft (4 masses) and exciter shaft are attached through <code>GeneratorShaftCoupling</code>, with the stage torques from <code>PowerToStageTorque</code>.</p>
<p><b>Plot:</b> <code>gen.SPEED</code> (on top of <code>SMIB_LumpedMass</code>), <code>shaftTurbine.T_pu[1:4]</code>, <code>shaftExciter.T_pu[1]</code>.</p>
<p><b>Expected:</b> the same steady state as <code>SMIB_LumpedMass</code> (Te = 0.400 pu); section torques start at 0.120 / 0.224 / 0.312 / 0.400 / 0 pu (HP&ndash;IP, IP&ndash;LPA, LPA&ndash;LPB, LPB&ndash;GEN, GEN&ndash;EXC) and peak at 0.24 / 0.43 / 0.73 / 0.99 / 0.042 pu after the fault.
Te during the fault is the same as the lumped model (0.086&ndash;0.102 pu).
Linearized: electromechanical mode <b>1.21 Hz</b> (&sigma; = &minus;0.87 1/s) plus five torsional modes <b>14.42, 18.46, 23.34, 29.50, 43.32 Hz</b>
(the FBM modes scaled by about &radic;(50/60), since this network runs at 50 Hz).</p></html>"));
  end SMIB_MultiMass;

  model SMIB_MultiMassShaft "Same as SMIB_MultiMass, but with the one-block MultiMassShaft: results must be identical"
    extends OpenIPSL.Tests.BaseClasses.SMIB;
    parameter DataCenterMG.ComponentInventory.Generation.Examples.Data.FBMData d;
    OpenIPSL.Electrical.Machines.PSSE.GENROU gen(Tpd0=5, Tppd0=0.07, Tpq0=0.9, Tppq0=0.09, D=0,
      Xd=1.84, Xq=1.75, Xpd=0.41, Xpq=0.6, Xppd=0.2, Xl=0.12, S10=0.11, S12=0.39,
      Xppq=0.2, R_a=0, Xpp=0.2, H=d.Hgen, M_b=100e6,
      P_0=40000000, Q_0=5416582, v_0=1, angle_0=0.0706207825769)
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
<p>OpenIPSL SMIB base (fn = 50 Hz), solid three-phase fault at bus FAULT from 2.00 to 2.15 s. Results checked in OpenModelica 1.27.2 with OpenIPSL 3.1.0.</p>
<p><b>What it tests:</b> the one-block <code>MultiMassShaft</code> wired into the same machine; it must reproduce <code>SMIB_MultiMass</code> exactly.</p>
<p><b>Plot:</b> <code>shaft.T_turb[1:4]</code>, <code>shaft.T_exc</code> (on top of <code>SMIB_MultiMass</code>).</p>
<p><b>Expected:</b> identical to <code>SMIB_MultiMass</code>: <code>shaft.T_turb</code> = 0.120, 0.224, 0.312, 0.400 pu at start, peaks 0.24 / 0.43 / 0.73 / 0.99 pu, <code>shaft.T_exc</code> peak 0.042 pu;
modes 1.21, 14.42, 18.46, 23.34, 29.50, 43.32 Hz.</p></html>"));
  end SMIB_MultiMassShaft;

end Coupling;
