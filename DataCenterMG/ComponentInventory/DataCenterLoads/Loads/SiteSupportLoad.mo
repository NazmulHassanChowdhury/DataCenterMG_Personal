within DataCenterMG.ComponentInventory.DataCenterLoads.Loads;
model SiteSupportLoad "Data center site-support load (lighting, offices): constant impedance"
  extends BaseClasses.baseZIPScaled(
    final a=Complex(0, 0),
    final b=Complex(1, 1));
equation
  kLoadP = 1;
  kLoadQ = 1;
  annotation (Documentation(info="<html>
<p>Site-support load (lighting, small appliances, office electronics): generally under
10&nbsp;% of the site load, with negligible dynamics; following PNNL-38817 it is modeled
as constant impedance: the PSS&reg;E ZIP load with all of <code>S_p</code> transferred to
constant admittance.</p>
<p>It uses the same current-injection base as the other data center loads
(<code>BaseClasses.baseZIPScaled</code>), so it has no false <code>v = 0</code> solution after a fault.</p>
</html>"));
end SiteSupportLoad;
