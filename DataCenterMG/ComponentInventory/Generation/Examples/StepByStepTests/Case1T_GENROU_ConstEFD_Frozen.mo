within DataCenterMG.ComponentInventory.Generation.Examples.StepByStepTests;
model Case1T_GENROU_ConstEFD_Frozen
  "FBM replica: GENROU, constant field, PMECH constant"
  extends StepByStepTests.FBM_Case1T_Base;
  annotation (Documentation(info="<html>
<p>The FBM paper assumes constant mechanical torque during the event. To reproduce it, the &quot;Frozen&quot; examples set every GGOV1 gain to zero, so PMECH stays exactly at 0.9 pu.</p>
<p>Closest to the FBM report (constant field voltage, constant mechanical torque).</p>
<p><b>Expected:</b> flat until 1 s, section torques 0.270, 0.504, 0.702, 0.900, 0 pu; PMECH = 0.900 pu throughout. Linearized: 1.92 Hz electromechanical; torsional <b>15.85, 20.22, 25.58, 32.33, 47.46 Hz</b> (FBM: 15.71, 20.21, 25.55, 32.28, 47.46). Fault at bus B 1.000&ndash;1.075 s: Te 0.48&ndash;0.90 pu; peak torques HP&ndash;IP 0.36, IP&ndash;LPA 0.67, LPA&ndash;LPB 1.19, LPB&ndash;GEN 1.49, GEN&ndash;EXC 0.056 pu.</p>
</html>"));
end Case1T_GENROU_ConstEFD_Frozen;
