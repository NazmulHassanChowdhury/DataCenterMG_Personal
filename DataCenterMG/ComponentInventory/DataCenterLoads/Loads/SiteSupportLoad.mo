within DataCenterMG.ComponentInventory.DataCenterLoads.Loads;
model SiteSupportLoad "Data center site-support load (lighting, offices): constant impedance"
  extends OpenIPSL.Electrical.Loads.PSSE.Load(
    final a=Complex(0, 0),
    final b=Complex(1, 1));
  annotation (Documentation(info="<html>
<p>Site-support load (lighting, small appliances, office electronics): generally under
10&nbsp;% of the site load, with negligible dynamics; following PNNL-38817 it is modeled
as constant impedance. Implemented as the OpenIPSL PSS&reg;E load with all of
<code>S_p</code> transferred to constant admittance.</p>
</html>"));
end SiteSupportLoad;
