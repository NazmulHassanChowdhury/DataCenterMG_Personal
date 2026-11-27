within DataCenterMG.ComponentInventory.Generation.GenUnit.Tests;
package GENDCO "GENDCO against GENROU in the OpenIPSL SMIB"
  extends Modelica.Icons.ExamplesPackage;

  partial model SMIB_Machine "OpenIPSL GENROU test machine in the SMIB, constant PMECH and EFD"
    extends OpenIPSL.Tests.BaseClasses.SMIB;
    replaceable OpenIPSL.Electrical.Machines.PSSE.GENROU gen
      constrainedby OpenIPSL.Electrical.Machines.PSSE.GENROU(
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
        H=4.28,
        M_b=100e6,
        P_0=40000000,
        Q_0=5416582,
        v_0=1,
        angle_0=0.070492225331847)
      annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));

  equation
    connect(gen.p, GEN1.p)
      annotation (Line(points={{-60,0},{-30,0}}, color={0,0,255}));
    connect(gen.PMECH0, gen.PMECH) annotation (Line(points={{-59,5},{-50,5},{-50,20},
            {-90,20},{-90,6},{-82,6}}, color={0,0,127}));
    connect(gen.EFD, gen.EFD0) annotation (Line(points={{-82,-6},{-90,-6},{-90,
            -20},{-50,-20},{-50,-5},{-59,-5}}, color={0,0,127}));
    annotation (experiment(StopTime=4, Interval=0.0002));
  end SMIB_Machine;

  model SMIB_GENROU "Reference"
    extends SMIB_Machine;
    annotation (Documentation(info="<html>
<p><b>Expected:</b> flat until 2 s (Te = 0.400 pu, ETERM = 1.000 pu). Linearized: electromechanical mode <b>0.99 Hz</b> (&sigma; = &minus;0.76 1/s).
During the solid fault (2.00&ndash;2.15 s) Te falls smoothly to 0.085 pu, with no 50 Hz component.</p></html>"));
  end SMIB_GENROU;

  model SMIB_GENDCO "GENDCO with Xext = 0.5 pu (pwLine 0.2 + parallel lines 0.1 + GENCLS X_d 0.2)"
    extends SMIB_Machine(redeclare
        DataCenterMG.ComponentInventory.Generation.GenUnit.GENDCO gen(Xext=0.5));
    annotation (Documentation(info="<html>
<p><b>Expected:</b> exactly the same steady state as <code>SMIB_GENROU</code> (Te = 0.400 pu, ETERM = 1.000 pu).
Linearized: the same 0.99 Hz mode plus a DC-offset pole pair at <b>49.17 Hz, &sigma; = &minus;23.6 1/s</b> (time constant about 42 ms).
At fault inception and clearing Te oscillates at 50 Hz: <b>&minus;1.12 to 1.90 pu</b> during the fault (GENROU: 0.085 to 0.400 pu).</p></html>"));
  end SMIB_GENDCO;

  model SMIB_GENDCO_NoXext "Diagnostic: Xext = 0 shows why Xext is needed on a phasor network"
    extends SMIB_Machine(redeclare
        DataCenterMG.ComponentInventory.Generation.GenUnit.GENDCO gen(Xext=0));
    annotation (Documentation(info="<html>
<p>The test exists only to show what goes wrong withouti Xext (a 172.6 Hz mode).</p>
<p><b>Expected:</b> the extra pole pair sits at <b>172.6 Hz, &sigma; = &minus;49.4 1/s</b>, about fn&middot;(X&quot;+X_net)/X&quot;, far above the 50 Hz network. That mode is not physical: the phasor network has no inductance dynamics, so the stator transient must carry the network reactance through Xext.</p>
</html>"));
  end SMIB_GENDCO_NoXext;
end GENDCO;
