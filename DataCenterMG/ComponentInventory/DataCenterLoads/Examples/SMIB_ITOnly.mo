within DataCenterMG.ComponentInventory.DataCenterLoads.Examples;
model SMIB_ITOnly "SMIB_SeparateLoads with the IT (AI-training) load only"
  extends SMIB_SeparateLoads(useCooling=false, useSupport=false);
  annotation (experiment(StopTime=12, Interval=0.001, Tolerance=1e-06, __Dymola_Algorithm="Dassl"));
end SMIB_ITOnly;
