within DataCenterMG.ComponentInventory;
package BESS "Battery energy storage: grid-forming inverters (REGFM_A1, from OpenIPSL) and their data center examples"
  annotation (Documentation(info="<html>
<p>The grid-forming BESS of the data center microgrid. The inverter model itself is <b>not copied</b> here: it is
<code>OpenIPSL.Electrical.GFCs.GFMs.REGFMA1</code> (OpenIPSL master, 3.2.0-dev), implemented and validated against
PNNL's PSS&reg;E results by L. Vanfretti. This package only adds what the project needs on top of it:</p>
<ul>
<li><code>REGFMA1_BESS</code>: REGFM_A1 with the parameters of PNNL-35110 (Table 1) for a battery (negative Pmin), so it can charge as well as discharge.</li>
<li><code>Examples</code>: the BESS with the data center load of <code>DataCenterLoads</code>, grid-connected and islanded.</li>
</ul>
<p>The validation of REGFM_A1 itself is in <code>OpenIPSL.Tests.GFCs.GFMs.REGFMA1.PNNL</code> (seven PNNL cases with PSS&reg;E reference data).</p>
<p><code>Test.MO_alt</code> is the earlier NYPA-based test; it needs the <code>nypaAGILeComponents</code> library and is kept only for reference.</p>
</html>"));
end BESS;
