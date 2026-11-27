within DataCenterMG.ComponentInventory.DataCenterLoads.Loads.BaseClasses;
partial model baseZIPScaled
  "PSS/E ZIP load whose P and Q are scaled by time-varying multipliers (current-injection form)"
  extends OpenIPSL.Electrical.Loads.PSSE.BaseClasses.baseLoad;
  Real kLoadP "Active power multiplier (=1 at the power-flow point)";
  Real kLoadQ "Reactive power multiplier (=1 at the power-flow point)";
protected
  constant Real v_eps = 1e-3 "Voltage floor used only inside the constant-current term, pu";
  Real kPv2 "kP/v^2: constant-power share expressed as an admittance";
  Real G "Equivalent load conductance, pu on S_b";
  Real B "Equivalent load susceptance (load convention, Q = B*v^2), pu on S_b";
equation
  // Same ZIP law as the OpenIPSL PSS/E load, P = kLoadP*(kI*S_I.re*v + S_Y.re*v^2 + kP*S_P.re),
  // but written as an admittance G + jB so that the current goes to zero with the voltage.
  // In the power form P = v*i, the low-voltage characteristic (kP ~ v^2 below PQBRAK/2)
  // admits a false root v = 0 with any current; solvers can jump to it when a fault clears.
  kPv2 = if characteristic == 1 and v < PQBRAK/2 then 2/PQBRAK^2 else kP/max(v^2, v_eps^2);
  G = kLoadP*(kI*S_I.re/max(v, v_eps) + S_Y.re + kPv2*S_P.re);
  B = kLoadQ*(kI*S_I.im/max(v, v_eps) + S_Y.im + kPv2*S_P.im);
  // i = (G - jB)*v  =>  P = G*v^2, Q = B*v^2 (baseLoad defines P and Q from p.v and p.i)
  p.ir = G*p.vr + B*p.vi;
  p.ii = G*p.vi - B*p.vr;
  annotation (Documentation(info="<html>
<p>Extends the OpenIPSL PSS/E load base class (<code>baseLoad</code>), keeping its ZIP
composition (<code>S_p</code>, <code>S_i</code>, <code>S_y</code>, transfer fractions
<code>a</code>, <code>b</code>) and its low-voltage <code>PQBRAK</code> characteristic, and
multiplies the active and reactive parts by <code>kLoadP</code> and <code>kLoadQ</code>.
Extending models define the two multipliers. They must equal 1 at initialization for the
model to start from the power-flow solution.</p>
<p><b>Current-injection form.</b> The load is solved as an admittance,
<code>i = (G &minus; jB)&middot;v</code> with <code>G = P/v&sup2;</code> and
<code>B = Q/v&sup2;</code>. For any voltage above 1e-3 pu this is exactly the PSS/E ZIP law
(<code>P = kLoadP&middot;(kI&middot;S_I.re&middot;v + S_Y.re&middot;v&sup2; + kP&middot;S_P.re)</code>, and the
same for Q). The OpenIPSL form <code>P = v&middot;i</code> has a false solution at
<code>v = 0</code>: below <code>PQBRAK/2</code> the constant-power part falls as
<code>v&sup2;</code>, so a dead bus carrying any current satisfies every load equation.
Dymola's solver jumped to that root when the fault cleared in
<code>Examples.SMIB_DataCenter</code> and stayed there (the load looked stuck and every step
failed). With the current form, a dead bus draws no current, so it cannot balance the
network and the false root no longer exists.</p>
</html>"));
end baseZIPScaled;
