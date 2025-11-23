using System;
using System.Data;

namespace GCMS
{
    public partial class Default : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadStats();
                LoadRecentActivity();
            }
        }

        private void LoadStats()
        {
            // We need a more complex query to calculate 'Resting' status
            // 'Resting' is technically 'Available' in DB, but has not met the RestHours requirement yet.

            string sql = @"
                SELECT 
                    C.Status, 
                    C.RestHoursRequired,
                    (SELECT TOP 1 CheckInTime FROM UsageLogs L WHERE L.CartID = C.CartID ORDER BY CheckInTime DESC) as LastCheckIn
                FROM Carts C";

            DataTable dt = DbHelper.ExecuteQuery(sql);

            int available = 0;
            int resting = 0;
            int inUse = 0;
            int maintenance = 0;

            foreach (DataRow row in dt.Rows)
            {
                string status = row["Status"].ToString();

                if (status == "InUse")
                {
                    inUse++;
                }
                else if (status == "Maintenance" || status == "Disabled")
                {
                    maintenance++;
                }
                else if (status == "Available")
                {
                    // Check if it is Resting
                    bool isResting = false;
                    if (row["RestHoursRequired"] != DBNull.Value && row["LastCheckIn"] != DBNull.Value)
                    {
                        double reqRest = Convert.ToDouble(row["RestHoursRequired"]);
                        if (reqRest > 0)
                        {
                            DateTime lastIn = Convert.ToDateTime(row["LastCheckIn"]);
                            double hoursSinceCheckIn = (DateTime.Now - lastIn).TotalHours;

                            if (hoursSinceCheckIn < reqRest)
                            {
                                isResting = true;
                            }
                        }
                    }

                    if (isResting) resting++;
                    else available++;
                }
            }

            lblAvailableCount.InnerText = available.ToString();
            lblRestingCount.InnerText = resting.ToString();
            lblInUseCount.InnerText = inUse.ToString();
            lblMaintenanceCount.InnerText = maintenance.ToString();
        }

        private void LoadRecentActivity()
        {
            string sql = @"SELECT TOP 5 L.CheckOutTime, L.CheckInTime, L.DurationMinutes, C.CartNumber, U.FullName 
                           FROM UsageLogs L 
                           JOIN Carts C ON L.CartID = C.CartID 
                           JOIN Users U ON L.UserID = U.UserID 
                           ORDER BY L.CheckOutTime DESC";

            gvRecentLogs.DataSource = DbHelper.ExecuteQuery(sql);
            gvRecentLogs.DataBind();
        }
    }
}