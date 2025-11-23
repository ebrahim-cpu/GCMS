using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.UI.HtmlControls;
using System.IO;

namespace GCMS
{
    public partial class Users : System.Web.UI.Page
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
            string sql = "SELECT * FROM Users ORDER BY FullName";
            gvUsers.DataSource = DbHelper.ExecuteQuery(sql);
            gvUsers.DataBind();
        }

        protected void gvUsers_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            string userId = e.CommandArgument.ToString();

            if (e.CommandName == "EditUser")
            {
                OpenEditModal(userId);
            }
            else if (e.CommandName == "DeleteUser")
            {
                DeleteUser(userId);
            }
        }

        private void OpenEditModal(string userId)
        {
            string sql = "SELECT * FROM Users WHERE UserID = @uid";
            DataTable dt = DbHelper.ExecuteQuery(sql, new SqlParameter[] { new SqlParameter("@uid", userId) });
            if (dt.Rows.Count > 0)
            {
                DataRow r = dt.Rows[0];
                hdnEditUserID.Value = r["UserID"].ToString();
                txtFullName.Text = r["FullName"].ToString();
                ddlRole.SelectedValue = r["Role"].ToString();
                txtBadgeID.Text = r["BadgeID"].ToString();
                chkIsActive.Checked = Convert.ToBoolean(r["IsActive"]);

                BindUserFiles(userId);

                ScriptManager.RegisterStartupScript(this, this.GetType(), "EditModal",
                    "document.getElementById('pnlUserModal').style.display='flex'; " +
                    "document.getElementById('modalTitle').innerText='Edit User'; " +
                    "document.getElementById('" + gvUserFiles.ClientID + "').style.display='table';", true);
            }
        }

        protected void btnSaveUser_Click(object sender, EventArgs e)
        {
            int id = int.Parse(hdnEditUserID.Value);
            string name = txtFullName.Text.Trim();
            string role = ddlRole.SelectedValue;
            string badge = txtBadgeID.Text.Trim();
            bool active = chkIsActive.Checked;

            if (string.IsNullOrEmpty(name) || string.IsNullOrEmpty(badge)) return;

            try
            {
                if (id == 0) // Insert
                {
                    string sql = @"INSERT INTO Users (FullName, Role, BadgeID, IsActive) 
                                   VALUES (@n, @r, @b, @a); 
                                   SELECT CAST(SCOPE_IDENTITY() AS INT);";
                    object result = DbHelper.ExecuteScalar(sql, new SqlParameter[] {
                        new SqlParameter("@n", name), new SqlParameter("@r", role),
                        new SqlParameter("@b", badge), new SqlParameter("@a", active)
                    });

                    if (result != null) id = Convert.ToInt32(result);
                }
                else // Update
                {
                    string sql = @"UPDATE Users SET FullName=@n, Role=@r, BadgeID=@b, IsActive=@a 
                                   WHERE UserID=@id";
                    DbHelper.ExecuteNonQuery(sql, new SqlParameter[] {
                        new SqlParameter("@n", name), new SqlParameter("@r", role),
                        new SqlParameter("@b", badge), new SqlParameter("@a", active),
                        new SqlParameter("@id", id)
                    });
                }

                // Handle File Upload
                if (fuUserModal.HasFile && id > 0)
                {
                    string folderPath = Server.MapPath($"~/UserFiles/{id}/");
                    if (!Directory.Exists(folderPath)) Directory.CreateDirectory(folderPath);
                    fuUserModal.SaveAs(Path.Combine(folderPath, fuUserModal.FileName));
                }

                LoadData();
            }
            catch (SqlException ex)
            {
                if (ex.Number == 2627) // Unique constraint (BadgeID)
                {
                    ScriptManager.RegisterStartupScript(this, GetType(), "Alert", "alert('Error: Badge ID already exists.');", true);
                }
            }
        }

        private void DeleteUser(string userId)
        {
            // Delete physical files
            string folderPath = Server.MapPath($"~/UserFiles/{userId}/");
            if (Directory.Exists(folderPath)) Directory.Delete(folderPath, true);

            // Delete DB records (Handle FKs in UsageLogs if necessary, currently we might want to keep logs or soft delete)
            // For strict deletion:
            // DbHelper.ExecuteNonQuery("DELETE FROM UsageLogs WHERE UserID = @id", ...);

            // Assuming soft delete or cascade isn't setup, we try delete. 
            // If UsageLogs exist, this might fail due to FK. 
            // Option: Soft Delete
            // string sql = "UPDATE Users SET IsActive = 0 WHERE UserID = @id";

            // Option: Hard Delete (removing history)
            DbHelper.ExecuteNonQuery("DELETE FROM UsageLogs WHERE UserID = @id", new SqlParameter[] { new SqlParameter("@id", userId) });
            DbHelper.ExecuteNonQuery("DELETE FROM Users WHERE UserID = @id", new SqlParameter[] { new SqlParameter("@id", userId) });

            LoadData();
        }

        // ====================
        // File Management
        // ====================

        private void BindUserFiles(string userId)
        {
            string folderPath = Server.MapPath($"~/UserFiles/{userId}/");
            if (Directory.Exists(folderPath))
            {
                DirectoryInfo dir = new DirectoryInfo(folderPath);
                gvUserFiles.DataSource = dir.GetFiles();
                gvUserFiles.DataBind();
            }
            else
            {
                gvUserFiles.DataSource = null;
                gvUserFiles.DataBind();
            }
        }

        protected void gvUserFiles_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "DeleteFile")
            {
                string fileName = e.CommandArgument.ToString();
                string userId = hdnEditUserID.Value;
                string path = Server.MapPath($"~/UserFiles/{userId}/{fileName}");

                if (File.Exists(path)) File.Delete(path);

                BindUserFiles(userId);
                ScriptManager.RegisterStartupScript(this, this.GetType(), "KeepModalOpen", "document.getElementById('pnlUserModal').style.display='flex';", true);
            }
        }

        protected void gvUsers_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow)
            {
                var badge = (HtmlGenericControl)e.Row.FindControl("statusBadge");
                bool isActive = Convert.ToBoolean(DataBinder.Eval(e.Row.DataItem, "IsActive"));

                if (isActive)
                {
                    badge.Attributes["class"] += " bg-green-100 text-green-800";
                }
                else
                {
                    badge.Attributes["class"] += " bg-red-100 text-red-800";
                }
            }
        }
    }
}