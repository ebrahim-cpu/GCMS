using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

/// <summary>
/// Simple Data Access Layer for Web Forms
/// </summary>
public static class DbHelper
{
    // Ensure you have <add name="GCMSConnection" connectionString="..." /> in Web.config
    private static string ConnStr = ConfigurationManager.ConnectionStrings["GCMSConnection"]?.ConnectionString
                                    ?? "Server=www.kulimhitechpark.com;Database=kulimhit_GolfCartDB;User ID=chief_golfcart;Password=qwer@1234*;providerName=System.Data.SqlClient";

    public static DataTable ExecuteQuery(string query, SqlParameter[] parameters = null)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            using (SqlCommand cmd = new SqlCommand(query, conn))
            {
                if (parameters != null) cmd.Parameters.AddRange(parameters);
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    return dt;
                }
            }
        }
    }

    public static int ExecuteNonQuery(string query, SqlParameter[] parameters = null)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            using (SqlCommand cmd = new SqlCommand(query, conn))
            {
                if (parameters != null) cmd.Parameters.AddRange(parameters);
                conn.Open();
                return cmd.ExecuteNonQuery();
            }
        }
    }

    public static object ExecuteScalar(string query, SqlParameter[] parameters = null)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            using (SqlCommand cmd = new SqlCommand(query, conn))
            {
                if (parameters != null) cmd.Parameters.AddRange(parameters);
                conn.Open();
                return cmd.ExecuteScalar();
            }
        }
    }
}