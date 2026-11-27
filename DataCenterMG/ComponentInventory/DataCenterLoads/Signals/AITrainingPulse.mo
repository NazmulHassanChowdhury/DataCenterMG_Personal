within DataCenterMG.ComponentInventory.DataCenterLoads.Signals;
block AITrainingPulse
  "Simplified AI-training power waveform (phasor-domain port of PNNL DML load_ai_train)"
  extends Modelica.Blocks.Icons.Block;
  import Modelica.Units.SI;

  parameter SI.Frequency f_slow = 1.0 "Compute/rest frequency (slow variation)";
  parameter Integer n_fast(min=1) = 10
    "Compute-block frequency as an integer multiple of f_slow (PNNL: e.g. 10, 16, 20)";
  parameter Real D_slow(min=0, max=1) = 0.5
    "Fraction of each slow period spent in the compute phase";
  parameter Real D_fast(min=0, max=1) = 0.5
    "Fraction of each compute block at compute loading (rest of the block at resting load)";
  parameter OpenIPSL.Types.PerUnit P_compute = 1.0
    "Active power at compute loading, pu of rated IT power";
  parameter OpenIPSL.Types.PerUnit P_rest = 0.3
    "Active power at resting load, pu of rated IT power";
  parameter SI.Time T_step(min=1e-6) = 0.005
    "Time constant of the first-order filter on the load steps (PSU filtering; PNNL: several ms)";
  parameter SI.Time t_start = 1.0
    "Load is held at compute loading until this time";

  Modelica.Blocks.Interfaces.RealOutput y(start=1)
    "Load multiplier, relative to compute loading (=1 at initialization)"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));
  Real y_raw "Unfiltered multiplier";
  final parameter SI.Frequency f_fast = n_fast*f_slow "Compute-block frequency";

protected
  final parameter SI.Time Ts = 1/f_slow "Slow period";
  final parameter SI.Time Tf = Ts/n_fast "Compute-block period";
  final parameter Real r_rest = P_rest/P_compute "Resting/compute ratio";

initial equation
  y = 1;
equation
  assert(P_compute > 0, "AITrainingPulse: P_compute must be positive");
  y_raw = if time < t_start then 1
          elseif mod(time - t_start, Ts) < D_slow*Ts and mod(time - t_start, Tf) < D_fast*Tf then 1
          else r_rest;
  T_step*der(y) + y = y_raw;
  annotation (
    Icon(graphics={Line(points={{-80,-60},{-80,40},{-64,40},{-64,-20},{-48,-20},{-48,40},
              {-32,40},{-32,-20},{-16,-20},{-16,40},{0,40},{0,-60},{40,-60},{40,40},{56,40},
              {56,-20},{72,-20},{72,40},{80,40}}, color={0,0,127}),
                   Text(extent={{-100,-70},{100,-100}}, textString="AI pulse")}),
    Documentation(info="<html>
<p>Square-wave approximation of the site-level active power of a large AI-training
workload, following the <code>load_ai_train</code> component of the PNNL Data Center
Model Library (PNNL-38817, Sec. 6.12 / LDDL v3.2 Sec. 7.14). Each slow period
<code>1/f_slow</code> has a <i>compute phase</i> (fraction <code>D_slow</code>) in which the
load toggles between <code>P_compute</code> and <code>P_rest</code> at
<code>f_fast = n_fast&middot;f_slow</code>, followed by a <i>rest phase</i> at
<code>P_rest</code>. The steps are smoothed by a first-order filter
(<code>T_step</code>).</p>
<p><b>Output convention.</b> The output is the multiplier
<code>y = P(t)/P_compute</code>. Before <code>t_start</code> the load is held at compute
loading, so <code>y = 1</code>: the power-flow consumption <code>P_0</code> of the load
fed by this block must therefore be the <i>compute-loading</i> power.</p>
<p><b>Assumptions to check against PNNL Fig. 51/73.</b> The PNNL documentation gives the
parameters but not the duty cycles; <code>D_slow</code> and <code>D_fast</code> are exposed
so the waveform can be matched to the reference figure. Choose <code>D_slow&middot;n_fast</code>
as an integer so the compute phase contains whole compute blocks.</p>
<p><b>Validity.</b> The AI workload is not truly periodic (the pattern changes over
weeks); the periodic waveform is an approximation valid over the analysis window.
Content near and above the bandwidth of phasor-domain models (roughly 10&ndash;15 Hz)
should be compared with EMT results via PSD, not trusted waveform-for-waveform.
For measured profiles use <a href=\"modelica://DataCenterMG.DataCenterLoads.Signals.LoadProfilePlayback\">LoadProfilePlayback</a>.</p>
</html>"));
end AITrainingPulse;
