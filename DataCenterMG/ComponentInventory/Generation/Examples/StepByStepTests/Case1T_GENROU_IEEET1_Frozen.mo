within DataCenterMG.ComponentInventory.Generation.Examples.StepByStepTests;
model Case1T_GENROU_IEEET1_Frozen "GENROU with IEEET1"
  extends StepByStepTests.FBM_Case1T_Base(useExciter=true);
  annotation (Documentation(info="<html>
<p>The FBM paper assumes constant mechanical torque during the event. To reproduce it, the &quot;Frozen&quot; examples set every GGOV1 gain to zero, so PMECH stays exactly at 0.9 pu.</p>
<p><b>Expected:</b> EFD starts at 2.321 pu and peaks at 2.99 pu after the fault; peak LPB&ndash;GEN torque 1.50 pu, GEN&ndash;EXC 0.056 pu.</p>
</html>"));
end Case1T_GENROU_IEEET1_Frozen;
