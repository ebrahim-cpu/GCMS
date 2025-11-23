using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace GCMS
{
    public partial class Maintenance : System.Web.UI.Page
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
            // Load Carts Dropdown
            string sqlCarts = "SELECT CartID, (CartNumber + ' (' + Status + ')') as CartDisplay FROM Carts";
            ddlMaintCarts.DataSource = DbHelper.ExecuteQuery(sqlCarts);
            ddlMaintCarts.DataBind();
            ddlMaintCarts.Items.Insert(0, new ListItem("-- Select Cart --", "0"));

            LoadGrid();
        }

        private void LoadGrid()
        {
            string sqlHist = @"SELECT M.MaintID, M.ServiceDate, M.ServiceType, M.Description, M.Cost, C.CartNumber 
                               FROM MaintenanceLogs M 
                               JOIN Carts C ON M.CartID = C.CartID 
                               ORDER BY ServiceDate DESC";
            gvMaint.DataSource = DbHelper.ExecuteQuery(sqlHist);
            gvMaint.DataBind();
        }

        // ====================
        // CRUD Operations
        // ====================

        protected void gvMaint_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            string maintId = e.CommandArgument.ToString();

            if (e.CommandName == "EditMaint")
            {
                OpenEditModal(maintId);
            }
            else if (e.CommandName == "DeleteMaint")
            {
                DeleteMaintenance(maintId);
            }
        }

        private void OpenEditModal(string maintId)
        {
            string sql = "SELECT * FROM MaintenanceLogs WHERE MaintID = @mid";
            DataTable dt = DbHelper.ExecuteQuery(sql, new SqlParameter[] { new SqlParameter("@mid", maintId) });
            if (dt.Rows.Count > 0)
            {
                DataRow r = dt.Rows[0];
                hdnEditMaintID.Value = r["MaintID"].ToString();
                ddlMaintCarts.SelectedValue = r["CartID"].ToString();
                ddlServiceType.SelectedValue = r["ServiceType"].ToString();
                txtCost.Text = r["Cost"].ToString();
                txtDesc.Text = r["Description"].ToString();
                if (r["ServiceDate"] != DBNull.Value)
                    txtServiceDate.Text = Convert.ToDateTime(r["ServiceDate"]).ToString("yyyy-MM-dd");

                BindMaintFiles(maintId);

                ScriptManager.RegisterStartupScript(this, this.GetType(), "EditModal",
                    "openModal('pnlMaintModal', 'Edit'); " +
                    "document.getElementById('" + gvMaintFiles.ClientID + "').style.display='table';", true);
            }
        }

        protected void btnSaveMaint_Click(object sender, EventArgs e)
        {
            int id = int.Parse(hdnEditMaintID.Value);
            int cartId = int.Parse(ddlMaintCarts.SelectedValue);
            if (cartId == 0) return;

            string type = ddlServiceType.SelectedValue;
            string desc = txtDesc.Text;
            decimal cost = 0; decimal.TryParse(txtCost.Text, out cost);
            object date = string.IsNullOrEmpty(txtServiceDate.Text) ? (object)DBNull.Value : DateTime.Parse(txtServiceDate.Text);

            if (id == 0) // Insert
            {
                string sqlLog = @"INSERT INTO MaintenanceLogs (CartID, ServiceType, Description, Cost, ServiceDate) 
                                  VALUES (@cid, @type, @desc, @cost, @date);
                                  SELECT CAST(SCOPE_IDENTITY() AS INT);";

                SqlParameter[] p = {
                    new SqlParameter("@cid", cartId),
                    new SqlParameter("@type", type),
                    new SqlParameter("@desc", desc),
                    new SqlParameter("@cost", cost),
                    new SqlParameter("@date", date)
                };

                object result = DbHelper.ExecuteScalar(sqlLog, p);
                if (result != null) id = Convert.ToInt32(result);

                // Only update cart status on NEW logs to avoid accidental overrides during edits
                if (chkRelease.Checked)
                {
                    string sqlUpdate = "UPDATE Carts SET Status = 'Available', LastServiceDate = @date WHERE CartID = @cid";

                    if (type == "Routine")
                    {
                        // Bump service due logic
                        sqlUpdate = @"UPDATE Carts 
                                      SET Status = 'Available', LastServiceDate = @date, NextServiceDueHours = TotalHours + 100 
                                      WHERE CartID = @cid";
                    }
                    DbHelper.ExecuteNonQuery(sqlUpdate, new SqlParameter[] { new SqlParameter("@date", date), new SqlParameter("@cid", cartId) });
                }
                else
                {
                    // If not releasing, ensure it's marked as Maintenance
                    DbHelper.ExecuteNonQuery("UPDATE Carts SET Status = 'Maintenance' WHERE CartID = @cid", new SqlParameter[] { new SqlParameter("@cid", cartId) });
                }
            }
            else // Update
            {
                string sql = @"UPDATE MaintenanceLogs SET CartID=@cid, ServiceType=@type, Description=@desc, Cost=@cost, ServiceDate=@date 
                               WHERE MaintID=@id";
                DbHelper.ExecuteNonQuery(sql, new SqlParameter[] {
                    new SqlParameter("@cid", cartId),
                    new SqlParameter("@type", type),
                    new SqlParameter("@desc", desc),
                    new SqlParameter("@cost", cost),
                    new SqlParameter("@date", date),
                    new SqlParameter("@id", id)
                });
            }

            // Handle File Upload (Stored in ~/MaintenanceFiles/{MaintID}/)
            if (fuMaintModal.HasFile && id > 0)
            {
                string folderPath = Server.MapPath($"~/MaintenanceFiles/{id}/");
                if (!Directory.Exists(folderPath)) Directory.CreateDirectory(folderPath);
                fuMaintModal.SaveAs(Path.Combine(folderPath, fuMaintModal.FileName));
            }

            LoadData();
        }

        private void DeleteMaintenance(string maintId)
        {
            // 1. Delete physical files
            string folderPath = Server.MapPath($"~/MaintenanceFiles/{maintId}/");
            if (Directory.Exists(folderPath)) Directory.Delete(folderPath, true);

            // 2. Delete DB record
            DbHelper.ExecuteNonQuery("DELETE FROM MaintenanceLogs WHERE MaintID = @id", new SqlParameter[] { new SqlParameter("@id", maintId) });

            LoadData();
        }

        // ====================
        // File Management
        // ====================

        private void BindMaintFiles(string maintId)
        {
            string folderPath = Server.MapPath($"~/MaintenanceFiles/{maintId}/");
            if (Directory.Exists(folderPath))
            {
                DirectoryInfo dir = new DirectoryInfo(folderPath);
                gvMaintFiles.DataSource = dir.GetFiles();
                gvMaintFiles.DataBind();
            }
            else
            {
                gvMaintFiles.DataSource = null;
                gvMaintFiles.DataBind();
            }
        }

        protected void gvMaintFiles_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "DeleteFile")
            {
                string fileName = e.CommandArgument.ToString();
                string maintId = hdnEditMaintID.Value;
                string path = Server.MapPath($"~/MaintenanceFiles/{maintId}/{fileName}");

                if (File.Exists(path)) File.Delete(path);

                // Rebind and keep modal open
                BindMaintFiles(maintId);
                ScriptManager.RegisterStartupScript(this, this.GetType(), "KeepModalOpen", "openModal('pnlMaintModal', 'Edit');", true);
            }
        }
    }
}