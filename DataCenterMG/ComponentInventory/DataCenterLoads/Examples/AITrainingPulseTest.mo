within DataCenterMG.ComponentInventory.DataCenterLoads.Examples;
model AITrainingPulseTest "Waveform check of the AI training pulse"
  extends Modelica.Icons.Example;
  Signals.AITrainingPulse pulse(
    f_slow=1,
    n_fast=10,
    D_slow=0.7,
    D_fast=0.5,
    P_compute=1.0,
    P_rest=0.6,
    T_step=0.005,
    t_start=1) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  annotation (experiment(StopTime=5, Interval=0.0005),
    Documentation(info="<html>
<p>Plots <code>pulse.y</code> (filtered) and <code>pulse.y_raw</code>: 1&nbsp;Hz
compute/rest cycle with 70&nbsp;% compute phase made of 10&nbsp;Hz compute blocks,
resting load 0.6&nbsp;pu. Compare with PNNL-38817 Fig. 51 when tuning
<code>D_slow</code>/<code>D_fast</code>.</p>
</html>"));
end AITrainingPulseTest;
