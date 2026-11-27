within DataCenterMG.ComponentInventory.DataCenterLoads.Loads.BaseClasses;
partial model baseZIPScaled
  "PSS/E ZIP load whose P and Q are scaled by time-varying multipliers"
  extends OpenIPSL.Electrical.Loads.PSSE.BaseClasses.baseLoad;
  Real kLoadP "Active power multiplier (=1 at the power-flow point)";
  Real kLoadQ "Reactive power multiplier (=1 at the power-flow point)";
equation
  kLoadP*(kI*S_I.re*v + S_Y.re*v^2 + kP*S_P.re) = P;
  kLoadQ*(kI*S_I.im*v + S_Y.im*v^2 + kP*S_P.im) = Q;
  annotation (Documentation(info="<html>
<p>Extends the OpenIPSL PSS/E load base class (<code>baseLoad</code>), keeping its ZIP
composition (<code>S_p</code>, <code>S_i</code>, <code>S_y</code>, transfer fractions
<code>a</code>, <code>b</code>) and its low-voltage <code>PQBRAK</code> characteristic, and
multiplies the active and reactive parts by <code>kLoadP</code> and <code>kLoadQ</code>.
Extending models define the two multipliers. They must equal 1 at initialization for the
model to start from the power-flow solution.</p>
</html>"));
end baseZIPScaled;
