within DataCenterMG.ComponentInventory.DataCenterLoads.Examples;
model SMIB_CoolingOnly "SMIB_SeparateLoads with the cooling load only (drop-out and restart)"
  extends SMIB_SeparateLoads(useIT=false, useSupport=false);
  annotation (experiment(StopTime=12, Interval=0.001, Tolerance=1e-06, __Dymola_Algorithm="Dassl"));
end SMIB_CoolingOnly;
