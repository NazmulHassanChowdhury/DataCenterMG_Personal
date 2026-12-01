within DataCenterMG.ComponentInventory.BESS;
model REGFMA1_BESS
  "Grid-forming BESS: OpenIPSL REGFM_A1 (droop control, P/Q limiters, clamp current limiter) with battery parameters"
  extends OpenIPSL.Electrical.GFCs.GFMs.REGFMA1.Variants.REGFMA1(
    R_a=0.003,
    X_d=0.15,
    Tr=0.01,
    qTr=0.01,
    Tvf=0.01,
    EMax=1.15,
    EMin=0,
    Pmax=0.9,
    Pmin=-0.9,
    Qmax=0.44,
    Qmin=-0.44,
    mp=0.01,
    mq=0.05,
    kppmax=0.01,
    kipmax=0.1,
    kpqmax=3.0,
    kiqmax=20.0,
    kpv=0.0,
    kiv=5.86,
    QVFlag_val_k=true,
    VFlag_val_k=true,
    Imax=2.0);
  annotation (Documentation(info="<html>
<p><code>OpenIPSL.Electrical.GFCs.GFMs.REGFMA1.Variants.REGFMA1</code> with the example values of PNNL-35110, Table 1
(the values of PNNL's validation cases), except:</p>
<ul>
<li><code>Pmin = -Pmax</code>: a battery also charges (PNNL-35110: &quot;should be negative when representing energy storage systems&quot;);</li>
<li><code>R_a = 0.003</code> pu, a small converter resistance.</li>
</ul>
<p>Set <code>M_b</code> (rating) and the power-flow values <code>P_0</code>, <code>Q_0</code>, <code>v_0</code>, <code>angle_0</code> where it is used.
The current limiter is replaceable (clamp by default, as PSS&reg;E; virtual resistor; either; none).
Connect <code>Pref0</code> to <code>Pref</code> and <code>Vref0</code> to <code>Vref</code> for constant set points.</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Symbol</th><th>Value</th><th>Meaning</th></tr>
<tr><td>X_d</td><td>0.15 pu</td><td>Coupling reactance (decouples P from Q)</td></tr>
<tr><td>mp, mq</td><td>0.01, 0.05 pu</td><td>P-f and Q-V droop gains</td></tr>
<tr><td>Pmax, Pmin</td><td>0.9, -0.9 pu</td><td>Active power limits (overload mitigation, kppmax, kipmax)</td></tr>
<tr><td>Qmax, Qmin</td><td>0.44, -0.44 pu</td><td>Reactive power limits (kpqmax, kiqmax)</td></tr>
<tr><td>Imax</td><td>2.0 pu</td><td>Transient current limit of the fault current limiter</td></tr>
<tr><td>VFlag, QVFlag</td><td>1, 1</td><td>Regulate the terminal voltage; plant controller changes Vref</td></tr>
</table>
</html>"));
end REGFMA1_BESS;
