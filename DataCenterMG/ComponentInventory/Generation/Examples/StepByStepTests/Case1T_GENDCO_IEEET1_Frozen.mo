within DataCenterMG.ComponentInventory.Generation.Examples.StepByStepTests;
model Case1T_GENDCO_IEEET1_Frozen
  "Full unit: six-mass v3 shaft + GENDCO + IEEET1 + GGOV1"
  extends StepByStepTests.FBM_Case1T_Base(useExciter=true, redeclare
      GenUnit.GENDCO gen(Xext=d.XT + d.XL - d.XC + d.XSYS));
  annotation (Documentation(info="<html>
<p>The FBM paper assumes constant mechanical torque during the event. To reproduce it, the &quot;Frozen&quot; examples set every GGOV1 gain to zero, so PMECH stays exactly at 0.9 pu.</p>
<p><b>Expected:</b> flat until 1 s (section torques 0.270, 0.504, 0.702, 0.900, 0 pu; EFD = 2.321 pu; PMECH = 0.900 pu). Linearized: 1.92 Hz; torsional 15.86, 20.22, 25.59, 32.35, 47.46 Hz; DC-offset mode <b>59.77 Hz, &sigma; = &minus;23.8 1/s</b>. Fault: Te &minus;0.71 to 2.02 pu; peak torques HP&ndash;IP 0.47, IP&ndash;LPA 0.79, LPA&ndash;LPB 1.46, LPB&ndash;GEN 2.01, GEN&ndash;EXC 0.088 pu; EFD peaks at 2.96 pu.</p>
</html>"));
end Case1T_GENDCO_IEEET1_Frozen;
