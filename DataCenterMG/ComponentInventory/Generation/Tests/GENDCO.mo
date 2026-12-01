within DataCenterMG.ComponentInventory.Generation.GenUnit.Tests;
package GENDCO "GENDCO against GENROU in the OpenIPSL SMIB"
  extends Modelica.Icons.ExamplesPackage;

  partial model SMIB_Machine "OpenIPSL GENROU test machine in the SMIB, constant PMECH and EFD"
    extends OpenIPSL.Tests.BaseClasses.SMIB;
    replaceable OpenIPSL.Electrical.Machines.PSSE.GENROU gen
      constrainedby OpenIPSL.Electrical.Machines.PSSE.GENROU(Tpd0=5, Tppd0=0.07, Tpq0=0.9, Tppq0=0.09, D=0,
      Xd=1.84, Xq=1.75, Xpd=0.41, Xpq=0.6, Xppd=0.2, Xl=0.12, S10=0.11, S12=0.39,
      Xppq=0.2, R_a=0, Xpp=0.2, H=4.28, M_b=100e6,
      P_0=40000000, Q_0=5416582, v_0=1, angle_0=0.0706207825769)
      annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));

  equation
    connect(gen.p, GEN1.p)
      annotation (Line(points={{-60,0},{-30,0}}, color={0,0,255}));
    connect(gen.PMECH0, gen.PMECH) annotation (Line(points={{-59,5},{-50,5},{-50,20},
            {-90,20},{-90,6},{-82,6}}, color={0,0,127}));
    connect(gen.EFD0, gen.EFD) annotation (Line(points={{-82,-6},{-90,-6},{-90,-20},
            {-50,-20},{-50,-3},{-59,-3}}, color={0,0,127}));
    annotation (experiment(StopTime=4, Interval=0.0002));
  end SMIB_Machine;

  model SMIB_GENROU "Reference"
    extends SMIB_Machine;
    annotation (Documentation(info="<html>
<p>OpenIPSL SMIB base (fn = 50 Hz), solid three-phase fault at bus FAULT from 2.00 to 2.15 s. Results checked in OpenModelica 1.27.2 with OpenIPSL 3.1.0.</p>
<p><b>What it tests:</b> the reference machine (OpenIPSL GENROU, H = 4.28 s, constant PMECH and EFD) for the GENDCO tests.</p>
<p><b>Plot:</b> <code>gen.Te</code> (zoom 1.95&ndash;2.35 s), <code>gen.SPEED</code>.</p>
<p><b>Expected:</b> flat until 2 s (Te = 0.400 pu, ETERM = 1.000 pu). During the fault Te falls smoothly to 0.085&ndash;0.095 pu, with no 50 Hz component; after clearing it swings between 0.20 and 0.68 pu.
Linearized: electromechanical mode <b>0.99 Hz</b> (&sigma; = &minus;0.76 1/s).</p></html>"));
  end SMIB_GENROU;

  model SMIB_GENDCO "GENDCO with Xext = 0.5 pu (pwLine 0.2 + parallel lines 0.1 + GENCLS X_d 0.2)"
    extends SMIB_Machine(redeclare
        DataCenterMG.ComponentInventory.Generation.GenUnit.GENDCO gen(Xext=0.5));
    annotation (Documentation(info="<html>
<p>OpenIPSL SMIB base (fn = 50 Hz), solid three-phase fault at bus FAULT from 2.00 to 2.15 s. Results checked in OpenModelica 1.27.2 with OpenIPSL 3.1.0.</p>
<p><b>What it tests:</b> GENDCO with Xext = 0.5 pu (pwLine 0.2 + parallel lines 0.1 + GENCLS X_d 0.2) in place of GENROU: same steady state, plus the DC-offset torque.</p>
<p><b>Plot:</b> <code>gen.Te</code> on top of <code>SMIB_GENROU</code>, zoom 1.95&ndash;2.35 s.</p>
<p><b>Expected:</b> exactly the same steady state as <code>SMIB_GENROU</code> (Te = 0.400 pu, ETERM = 1.000 pu).
At fault inception and clearing Te oscillates at 50 Hz: <b>&minus;1.12 to 1.90 pu</b> during the fault and &minus;0.12 to 1.31 pu after clearing (GENROU: 0.085 to 0.095 pu, then 0.20 to 0.68 pu).
Linearized: 0.99 Hz (&sigma; = &minus;0.78 1/s) and the DC-offset mode <b>49.17 Hz</b> (&sigma; = &minus;23.6 1/s, decays in about 40 ms).</p></html>"));
  end SMIB_GENDCO;

  model SMIB_GENDCO_NoXext "Diagnostic: Xext = 0 shows why Xext is needed on a phasor network"
    extends SMIB_Machine(redeclare
        DataCenterMG.ComponentInventory.Generation.GenUnit.GENDCO gen(Xext=0));
    annotation (Documentation(info="<html>
<p>OpenIPSL SMIB base (fn = 50 Hz), solid three-phase fault at bus FAULT from 2.00 to 2.15 s. Results checked in OpenModelica 1.27.2 with OpenIPSL 3.1.0.</p>
<p><b>What it tests:</b> a diagnostic: GENDCO with Xext = 0, to show why Xext is needed on a phasor network.</p>
<p><b>Plot:</b> <code>gen.Te</code>, zoom 1.95&ndash;2.10 s.</p>
<p><b>Expected:</b> Te &minus;1.49 to 1.90 pu during the fault, but the offset torque oscillates at <b>172.6 Hz, &sigma; = &minus;49.4 1/s</b>, about fn&middot;(X&quot;+X_net)/X&quot;, far above the 50 Hz network.
That mode is not physical: the phasor network has no inductance dynamics, so the stator transient must carry the network reactance through Xext.</p></html>"));
  end SMIB_GENDCO_NoXext;
end GENDCO;
