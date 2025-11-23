using System;
using System.Data.SqlClient;
using System.Web.UI;

namespace GCMS
{
    public partial class Admin : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // In a real scenario, check for Admin Role here
            // if (!User.IsInRole("Admin")) Response.Redirect("Default.aspx");
        }

        protected void btnResetHours_Click(object sender, EventArgs e)
        {
            try
            {
                // Reset all TotalHours to 0
                string sql = "UPDATE Carts SET TotalHours = 0";
                int rowsAffected = DbHelper.ExecuteNonQuery(sql);

                // Log the action (Simulated logging)
                // LogSystemAction("ResetMileage", User.Identity.Name);

                lblMsg.Text = $"Success: Mileage has been reset for {rowsAffected} carts.";
                lblMsg.CssClass = "block mt-4 font-bold text-green-600 bg-green-100 p-3 rounded border border-green-200";
            }
            catch (Exception ex)
            {
                lblMsg.Text = "Error: " + ex.Message;
                lblMsg.CssClass = "block mt-4 font-bold text-red-600 bg-red-100 p-3 rounded border border-red-200";
            }
        }
    }
}