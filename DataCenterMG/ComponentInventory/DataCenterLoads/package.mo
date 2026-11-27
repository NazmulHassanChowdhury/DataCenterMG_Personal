within DataCenterMG.ComponentInventory;
package DataCenterLoads "Positive-sequence models of AI data center loads (IT pulse load, cooling, site support)"
  annotation (Documentation(info="<html>
<p>Phasor-domain (RMS) data center load models for the GE Vernova data center microgrid
project, built on OpenIPSL. The site is decomposed following the PNNL Data Center Model
Library (PNNL-38817) taxonomy:</p>
<ul>
<li><b>IT load</b>: the dominant share; AI training makes it fluctuate strongly.
Driven by <a href=\"modelica://DataCenterMG.DataCenterLoads.Signals.AITrainingPulse\">AITrainingPulse</a>
(port of PNNL <code>load_ai_train</code>) or
<a href=\"modelica://DataCenterMG.DataCenterLoads.Signals.LoadProfilePlayback\">LoadProfilePlayback</a>
(port of PNNL <code>load_playback</code>).</li>
<li><b>Cooling load</b>: VFD-fed, dynamics set by the drive front end; drops out on
undervoltage and restarts.</li>
<li><b>Site-support load</b>: under 10&nbsp;% of the site, constant impedance.</li>
</ul>
<p>All load models extend the OpenIPSL PSS&reg;E load base class and drive <b>both P
and Q</b> with multipliers that equal 1 at the power-flow point, so every model
initializes from the power-flow solution.</p>
<p><b>Fidelity ladder.</b> This package covers Level 1 (aggregate loads). Level 2
(UPS with rectifier, DC link, inverter and battery DC/DC, plus mode logic) and Level 3
(the linearizable reduced model of Zhao &amp; Zhao, arXiv:2604.06624) connect to the
same <code>PwPin</code> interface.</p>
<p>Examples: <a href=\"modelica://DataCenterMG.DataCenterLoads.Examples\">Examples</a>.</p>
</html>"));
end DataCenterLoads;
