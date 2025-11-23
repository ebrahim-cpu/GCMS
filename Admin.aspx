<%@ Page Title="Admin Console" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Admin.aspx.cs" Inherits="GCMS.Admin" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="PageTitle" runat="server">
    Administrator Console
</asp:Content>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">

    <div class="grid grid-cols-1 gap-6">
        
        <!-- Fleet Maintenance Actions -->
        <div class="bg-white rounded-lg shadow-md p-6 border-t-4 border-red-600">
            <h3 class="text-xl font-bold text-gray-800 mb-2 flex items-center">
                <svg class="w-6 h-6 mr-2 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"></path></svg>
                Danger Zone
            </h3>
            <p class="text-gray-600 mb-6">
                Critical fleet operations. Actions performed here affect the entire database and usually cannot be undone.
            </p>

            <div class="space-y-4">
                
                <!-- Reset Mileage Item -->
                <div class="flex items-center justify-between p-4 bg-red-50 rounded-md border border-red-100">
                    <div>
                        <h4 class="font-bold text-red-800">Reset All Fleet Hours</h4>
                        <p class="text-sm text-red-600">Resets the 'Total Hours' counter for <strong>every</strong> golf cart in the system to zero. Use this at the start of a new season or after a fleet refurbishment.</p>
                    </div>
                    <asp:Button ID="btnResetHours" runat="server" Text="Reset to 0" 
                        CssClass="bg-red-600 hover:bg-red-700 text-white font-bold py-2 px-4 rounded shadow cursor-pointer transition" 
                        OnClientClick="return confirm('CRITICAL WARNING:\n\nThis will reset the Total Hours for ALL carts to 0.\n\nThis action cannot be undone.\n\nAre you absolutely sure?');"
                        OnClick="btnResetHours_Click" />
                </div>

            </div>
            
            <!-- Feedback Message -->
            <asp:Label ID="lblMsg" runat="server" CssClass="block mt-4 font-bold"></asp:Label>
        </div>

        <!-- Other Admin Panels (Placeholder for future expansion) -->
        <div class="bg-white rounded-lg shadow-md p-6 border-t-4 border-gray-500">
            <h3 class="text-xl font-bold text-gray-800 mb-4">System Info</h3>
            <div class="text-sm text-gray-600">
                <p><strong>Server Time:</strong> <%= DateTime.Now.ToString() %></p>
                <p><strong>Application Version:</strong> v1.2 (Web Forms)</p>
            </div>
        </div>

    </div>

</asp:Content>