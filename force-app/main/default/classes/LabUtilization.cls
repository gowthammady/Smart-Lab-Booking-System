public class LabUtilization {
    public Id labId { get; set; }
    public String labName { get; set; }
    public Integer bookingCount { get; set; }
    public Decimal utilizationPct { get; set; }
    
    public LabUtilization(Id labId, String labName, Integer bookingCount, Decimal utilizationPct) {
        this.labId = labId;
        this.labName = labName;
        this.bookingCount = bookingCount;
        this.utilizationPct = utilizationPct;
    }
}
