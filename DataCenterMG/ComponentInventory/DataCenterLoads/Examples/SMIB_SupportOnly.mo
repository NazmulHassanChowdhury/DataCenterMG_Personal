within DataCenterMG.ComponentInventory.DataCenterLoads.Examples;
model SMIB_SupportOnly "SMIB_SeparateLoads with the support only (constant impedance)"
  extends SMIB_SeparateLoads(useIT=false, useCooling=false);
  annotation (experiment(StopTime=12, Interval=0.001, Tolerance=1e-06, __Dymola_Algorithm="Dassl"));
end SMIB_SupportOnly;
