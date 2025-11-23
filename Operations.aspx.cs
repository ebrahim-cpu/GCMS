using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.UI.HtmlControls;
using System.IO;

namespace GCMS
{
    public partial class Operations : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadData();
            }
        }

        private void LoadData()
        {
            LoadLists();
            LoadFleetGrid();
        }

        private void LoadLists()
        {
            // STRATEGY: Fleet Balancing
            // We order by TotalHours ASC so the least used carts appear first.
            // This ensures "Under Utilized" carts are picked first by staff.
            string sqlAvail = @"
                SELECT CartID, (CartNumber + ' - ' + CAST(CAST(TotalHours AS DECIMAL(10,1)) AS VARCHAR) + 'h') as CartDisplay 
                FROM Carts 
                WHERE Status = 'Available' 
                ORDER BY TotalHours ASC";

            ddlAvailableCarts.DataSource = DbHelper.ExecuteQuery(sqlAvail);
            ddlAvailableCarts.DataTextField = "CartDisplay"; // Updated to use the display column
            ddlAvailableCarts.DataValueField = "CartID";
            ddlAvailableCarts.DataBind();
            ddlAvailableCarts.Items.Insert(0, new ListItem("-- Select Cart (Lowest Usage First) --", "0"));

            string sqlUsers = "SELECT UserID, FullName FROM Users WHERE IsActive = 1 ORDER BY FullName";
            ddlUsers.DataSource = DbHelper.ExecuteQuery(sqlUsers);
            ddlUsers.DataBind();
            ddlUsers.Items.Insert(0, new ListItem("-- Select User --", "0"));

            string sqlInUse = @"SELECT C.CartID, (C.CartNumber + ' - ' + U.FullName) as CartDisplay 
                                FROM Carts C 
                                JOIN UsageLogs L ON C.CartID = L.CartID 
                                JOIN Users U ON L.UserID = U.UserID
                                WHERE C.Status = 'InUse' AND L.CheckInTime IS NULL
                                ORDER BY L.CheckOutTime ASC";
            ddlRentedCarts.DataSource = DbHelper.ExecuteQuery(sqlInUse);
            ddlRentedCarts.DataBind();
            ddlRentedCarts.Items.Insert(0, new ListItem("-- Select to Return --", "0"));
        }

        private void LoadFleetGrid()
        {
            // We calculate the Average Fleet Hours to determine if a specific cart is "Under Utilized"
            string sql = @"
                DECLARE @AvgHours FLOAT;
                SELECT @AvgHours = AVG(TotalHours) FROM Carts;

                SELECT C.CartID, C.CartNumber, C.Status, C.TotalHours, C.NextServiceDueHours, C.RestHoursRequired,
                       (SELECT TOP 1 U.FullName FROM UsageLogs L 
                        JOIN Users U ON L.UserID = U.UserID 
                        WHERE L.CartID = C.CartID AND L.CheckInTime IS NULL) as CurrentUser,
                       (SELECT TOP 1 CheckInTime FROM UsageLogs L WHERE L.CartID = C.CartID ORDER BY CheckInTime DESC) as LastCheckIn,
                       @AvgHours as FleetAvg
                FROM Carts C
                ORDER BY C.CartNumber";

            gvCarts.DataSource = DbHelper.ExecuteQuery(sql);
            gvCarts.DataBind();
        }

        // ====================
        // Daily Operations
        // ====================

        protected void btnCheckOut_Click(object sender, EventArgs e)
        {
            int cartId = int.Parse(ddlAvailableCarts.SelectedValue);
            int userId = int.Parse(ddlUsers.SelectedValue);

            if (cartId == 0 || userId == 0)
            {
                lblMsgOut.Text = "Please select both a cart and a user.";
                lblMsgOut.Attributes["class"] = "text-sm font-semibold mt-2 text-red-600";
                return;
            }

            // 1. Check Rest Validation before acting
            bool isRestViolation = false;
            double restedHours = 0;
            double requiredRest = 0;

            string sqlCheck = @"SELECT TOP 1 C.RestHoursRequired, L.CheckInTime 
                                FROM Carts C
                                LEFT JOIN UsageLogs L ON C.CartID = L.CartID
                                WHERE C.CartID = @cid
                                ORDER BY L.CheckInTime DESC";

            DataTable dt = DbHelper.ExecuteQuery(sqlCheck, new SqlParameter[] { new SqlParameter("@cid", cartId) });

            if (dt.Rows.Count > 0)
            {
                DataRow r = dt.Rows[0];
                requiredRest = r["RestHoursRequired"] != DBNull.Value ? Convert.ToDouble(r["RestHoursRequired"]) : 0;

                if (r["CheckInTime"] != DBNull.Value && requiredRest > 0)
                {
                    DateTime lastIn = Convert.ToDateTime(r["CheckInTime"]);
                    restedHours = (DateTime.Now - lastIn).TotalHours;

                    if (restedHours < requiredRest)
                    {
                        isRestViolation = true;
                    }
                }
            }

            // 2. Perform Checkout
            string sqlLog = "INSERT INTO UsageLogs (CartID, UserID) VALUES (@cid, @uid)";
            DbHelper.ExecuteNonQuery(sqlLog, new SqlParameter[] { new SqlParameter("@cid", cartId), new SqlParameter("@uid", userId) });

            string sqlUpd = "UPDATE Carts SET Status = 'InUse' WHERE CartID = @cid";
            DbHelper.ExecuteNonQuery(sqlUpd, new SqlParameter[] { new SqlParameter("@cid", cartId) });

            // 3. Set Message Color based on Violation
            if (isRestViolation)
            {
                lblMsgOut.Text = $"WARNING: Cart checked out, but it only rested {restedHours:F1} hours (Required: {requiredRest:F1}).";
                lblMsgOut.Attributes["class"] = "text-sm font-semibold mt-2 text-red-600 bg-red-100 p-2 rounded block border border-red-200";
            }
            else
            {
                lblMsgOut.Text = "Cart checked out successfully.";
                lblMsgOut.Attributes["class"] = "text-sm font-semibold mt-2 text-green-600";
            }

            LoadData();
        }

        protected void btnCheckIn_Click(object sender, EventArgs e)
        {
            int cartId = int.Parse(ddlRentedCarts.SelectedValue);
            if (cartId == 0) return;

            string sqlUpdateLog = @"UPDATE UsageLogs 
                                    SET CheckInTime = GETDATE(), 
                                        DurationMinutes = DATEDIFF(MINUTE, CheckOutTime, GETDATE()) 
                                    WHERE CartID = @cid AND CheckInTime IS NULL;
                                    
                                    DECLARE @Dur INT;
                                    SELECT TOP 1 @Dur = DurationMinutes FROM UsageLogs WHERE CartID = @cid ORDER BY LogID DESC;
                                    
                                    UPDATE Carts 
                                    SET Status = 'Available', 
                                        TotalHours = TotalHours + (ISNULL(@Dur,0) / 60.0) 
                                    WHERE CartID = @cid";

            DbHelper.ExecuteNonQuery(sqlUpdateLog, new SqlParameter[] { new SqlParameter("@cid", cartId) });
            CheckMaintenanceAlert(cartId);
            lblMsgIn.Text = "Cart returned successfully.";
            LoadData();
        }

        private void CheckMaintenanceAlert(int cartId)
        {
            string sql = "SELECT TotalHours, NextServiceDueHours FROM Carts WHERE CartID = @cid";
            DataTable dt = DbHelper.ExecuteQuery(sql, new SqlParameter[] { new SqlParameter("@cid", cartId) });

            if (dt.Rows.Count > 0)
            {
                double total = Convert.ToDouble(dt.Rows[0]["TotalHours"]);
                double due = Convert.ToDouble(dt.Rows[0]["NextServiceDueHours"]);
                if (total >= due)
                    DbHelper.ExecuteNonQuery("UPDATE Carts SET Status = 'Maintenance' WHERE CartID = @cid", new SqlParameter[] { new SqlParameter("@cid", cartId) });
            }
        }

        // ====================
        // CRUD & File Management
        // ====================

        protected void gvCarts_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            string cartId = e.CommandArgument.ToString();

            if (e.CommandName == "EditCart")
            {
                OpenEditModal(cartId);
            }
            else if (e.CommandName == "DeleteCart")
            {
                DeleteCart(cartId);
            }
        }

        private void OpenEditModal(string cartId)
        {
            string sql = "SELECT * FROM Carts WHERE CartID = @cid";
            DataTable dt = DbHelper.ExecuteQuery(sql, new SqlParameter[] { new SqlParameter("@cid", cartId) });
            if (dt.Rows.Count > 0)
            {
                DataRow r = dt.Rows[0];
                hdnEditCartID.Value = r["CartID"].ToString();
                txtCartNumber.Text = r["CartNumber"].ToString();
                txtCartHours.Text = r["TotalHours"].ToString();
                txtServiceDue.Text = r["NextServiceDueHours"].ToString();
                txtRestHours.Text = r["RestHoursRequired"] != DBNull.Value ? r["RestHoursRequired"].ToString() : "0";

                ddlCartStatus.SelectedValue = r["Status"].ToString();
                if (r["PurchaseDate"] != DBNull.Value)
                    txtPurchaseDate.Text = Convert.ToDateTime(r["PurchaseDate"]).ToString("yyyy-MM-dd");

                BindModalFiles(cartId);

                ScriptManager.RegisterStartupScript(this, this.GetType(), "EditModal",
                    "document.getElementById('pnlCartModal').style.display='flex'; " +
                    "document.getElementById('modalTitle').innerText='Edit Cart'; " +
                    "document.getElementById('" + gvEditFiles.ClientID + "').style.display='table';", true);
            }
        }

        protected void btnSaveCart_Click(object sender, EventArgs e)
        {
            int id = int.Parse(hdnEditCartID.Value);
            string num = txtCartNumber.Text;
            double hours = double.Parse(txtCartHours.Text);
            double due = double.Parse(txtServiceDue.Text);
            double rest = 0; double.TryParse(txtRestHours.Text, out rest);
            object pDate = string.IsNullOrEmpty(txtPurchaseDate.Text) ? (object)DBNull.Value : DateTime.Parse(txtPurchaseDate.Text);
            string status = ddlCartStatus.SelectedValue;

            if (id == 0) // Insert
            {
                string sql = @"INSERT INTO Carts (CartNumber, TotalHours, NextServiceDueHours, RestHoursRequired, PurchaseDate, Status) 
                               VALUES (@n, @h, @d, @r, @p, @s); SELECT CAST(SCOPE_IDENTITY() AS INT);";
                object result = DbHelper.ExecuteScalar(sql, new SqlParameter[] {
                    new SqlParameter("@n", num), new SqlParameter("@h", hours),
                    new SqlParameter("@d", due), new SqlParameter("@r", rest),
                    new SqlParameter("@p", pDate), new SqlParameter("@s", status)
                });

                if (result != null) id = Convert.ToInt32(result);
            }
            else // Update
            {
                string sql = @"UPDATE Carts SET CartNumber=@n, TotalHours=@h, NextServiceDueHours=@d, RestHoursRequired=@r, PurchaseDate=@p, Status=@s 
                               WHERE CartID=@id";
                DbHelper.ExecuteNonQuery(sql, new SqlParameter[] {
                    new SqlParameter("@n", num), new SqlParameter("@h", hours),
                    new SqlParameter("@d", due), new SqlParameter("@r", rest),
                    new SqlParameter("@p", pDate), new SqlParameter("@s", status),
                    new SqlParameter("@id", id)
                });
            }

            if (fuCartModal.HasFile && id > 0)
            {
                string folderPath = Server.MapPath($"~/CartFiles/{id}/");
                if (!Directory.Exists(folderPath)) Directory.CreateDirectory(folderPath);
                fuCartModal.SaveAs(Path.Combine(folderPath, fuCartModal.FileName));
            }

            LoadData();
        }

        private void DeleteCart(string cartId)
        {
            string folderPath = Server.MapPath($"~/CartFiles/{cartId}/");
            if (Directory.Exists(folderPath)) Directory.Delete(folderPath, true);

            DbHelper.ExecuteNonQuery("DELETE FROM UsageLogs WHERE CartID = @id", new SqlParameter[] { new SqlParameter("@id", cartId) });
            DbHelper.ExecuteNonQuery("DELETE FROM MaintenanceLogs WHERE CartID = @id", new SqlParameter[] { new SqlParameter("@id", cartId) });
            DbHelper.ExecuteNonQuery("DELETE FROM Carts WHERE CartID = @id", new SqlParameter[] { new SqlParameter("@id", cartId) });

            LoadData();
        }

        private void BindModalFiles(string cartId)
        {
            string folderPath = Server.MapPath($"~/CartFiles/{cartId}/");
            if (Directory.Exists(folderPath))
            {
                DirectoryInfo dir = new DirectoryInfo(folderPath);
                gvEditFiles.DataSource = dir.GetFiles();
                gvEditFiles.DataBind();
            }
            else
            {
                gvEditFiles.DataSource = null;
                gvEditFiles.DataBind();
            }
        }

        protected void gvEditFiles_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "DeleteFile")
            {
                string fileName = e.CommandArgument.ToString();
                string cartId = hdnEditCartID.Value;
                string path = Server.MapPath($"~/CartFiles/{cartId}/{fileName}");

                if (File.Exists(path)) File.Delete(path);
                BindModalFiles(cartId);
                ScriptManager.RegisterStartupScript(this, this.GetType(), "KeepModalOpen", "document.getElementById('pnlCartModal').style.display='flex';", true);
            }
        }

        protected void gvCarts_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow)
            {
                var badge = (HtmlGenericControl)e.Row.FindControl("statusBadge");
                var lblResting = (Label)e.Row.FindControl("lblResting");
                string status = DataBinder.Eval(e.Row.DataItem, "Status").ToString();

                // Badge Styling
                badge.Attributes.Add("class", "badge " + (
                    status == "Available" ? "badge-available" :
                    status == "InUse" ? "badge-inuse" :
                    status == "Maintenance" ? "badge-maintenance" : "badge-disabled"
                ));

                // "Under Utilized" Logic
                double totalHours = Convert.ToDouble(DataBinder.Eval(e.Row.DataItem, "TotalHours"));
                double avgHours = DataBinder.Eval(e.Row.DataItem, "FleetAvg") != DBNull.Value ? Convert.ToDouble(DataBinder.Eval(e.Row.DataItem, "FleetAvg")) : 0;

                if (totalHours < (avgHours * 0.5) && status != "Disabled")
                {
                    // Append "Under Used" badge
                    badge.Attributes["class"] += " ring-2 ring-blue-500";
                    badge.Attributes["title"] = "This cart is under-utilized compared to fleet average.";
                }

                // Check Resting Status visual cue
                if (status == "Available")
                {
                    object lastCheckIn = DataBinder.Eval(e.Row.DataItem, "LastCheckIn");
                    object reqRest = DataBinder.Eval(e.Row.DataItem, "RestHoursRequired");

                    if (lastCheckIn != DBNull.Value && reqRest != DBNull.Value)
                    {
                        double required = Convert.ToDouble(reqRest);
                        if (required > 0)
                        {
                            double rested = (DateTime.Now - Convert.ToDateTime(lastCheckIn)).TotalHours;
                            if (rested < required)
                            {
                                lblResting.Visible = true;
                                lblResting.ToolTip = $"Rested {rested:F1} / {required} hrs";
                                badge.Attributes["class"] = "badge badge-maintenance";
                                badge.InnerText = "Resting";
                            }
                        }
                    }
                }
            }
        }
    }
}