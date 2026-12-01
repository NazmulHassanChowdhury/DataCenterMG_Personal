within DataCenterMG.ComponentInventory.Generation.Examples.StepByStepTests;
model Case1T_GENDCO_ConstEFD_Frozen
  "FBM with GENDCO (DC-offset torque), constant field"
  extends StepByStepTests.FBM_Case1T_Base(
                          redeclare GenUnit.GENDCO gen(Xext=d.XT + d.XL - d.XC
           + d.XSYS));
  annotation (Documentation(info="<html>
<p>The FBM paper assumes constant mechanical torque during the event. To reproduce it, the &quot;Frozen&quot; examples set every GGOV1 gain to zero, so PMECH stays exactly at 0.9 pu.</p>
<p>Xext = 0.14 + 0.50 &minus; 0.371 + 0.06 = 0.329 pu (prefault network seen from the generator).</p>
<p><b>Expected:</b> Te &minus;0.71 to 2.02 pu during the fault (60 Hz DC-offset torque); peak torques HP&ndash;IP 0.47, IP&ndash;LPA 0.79, LPA&ndash;LPB 1.45, LPB&ndash;GEN 2.01, GEN&ndash;EXC 0.088 pu, about one third above the GENROU case.</p>
</html>"));
end Case1T_GENDCO_ConstEFD_Frozen;
