<%@ Page Title="Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="GCMS.Default" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="PageTitle" runat="server">
    System Overview
</asp:Content>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    
    <!-- Stats Grid (Updated to 4 columns) -->
    <div class="grid grid-cols-1 md:grid-cols-4 gap-6 mb-8">
        <!-- Available -->
        <div class="bg-white rounded-lg shadow-md p-6 text-center border-t-4 border-green-500">
            <h3 runat="server" id="lblAvailableCount" class="text-4xl font-bold text-green-600">0</h3>
            <p class="text-gray-500 font-semibold mt-2 uppercase tracking-wider text-sm">Ready to Use</p>
        </div>
        <!-- Resting (New) -->
        <div class="bg-white rounded-lg shadow-md p-6 text-center border-t-4 border-purple-500">
            <h3 runat="server" id="lblRestingCount" class="text-4xl font-bold text-purple-600">0</h3>
            <p class="text-gray-500 font-semibold mt-2 uppercase tracking-wider text-sm">Resting (Cooldown)</p>
        </div>
        <!-- In Use -->
        <div class="bg-white rounded-lg shadow-md p-6 text-center border-t-4 border-blue-500">
            <h3 runat="server" id="lblInUseCount" class="text-4xl font-bold text-blue-600">0</h3>
            <p class="text-gray-500 font-semibold mt-2 uppercase tracking-wider text-sm">Currently in Use</p>
        </div>
        <!-- Maintenance -->
        <div class="bg-white rounded-lg shadow-md p-6 text-center border-t-4 border-red-500">
            <h3 runat="server" id="lblMaintenanceCount" class="text-4xl font-bold text-red-600">0</h3>
            <p class="text-gray-500 font-semibold mt-2 uppercase tracking-wider text-sm">Needs Maintenance</p>
        </div>
    </div>

    <!-- Recent Activity Section -->
    <div class="bg-white rounded-lg shadow-md p-6">
        <h2 class="text-lg font-bold text-gray-800 mb-4">Recent Activity</h2>
        
        <div class="overflow-x-auto">
            <asp:GridView ID="gvRecentLogs" runat="server" AutoGenerateColumns="False" 
                CssClass="min-w-full divide-y divide-gray-200" 
                GridLines="None"
                EmptyDataText="No recent activity recorded."
                EmptyDataRowStyle-CssClass="p-4 text-center text-gray-500 italic"
                HeaderStyle-CssClass="bg-gray-50 text-left text-xs font-medium text-gray-500 uppercase tracking-wider"
                RowStyle-CssClass="bg-white hover:bg-gray-50 transition">
                <Columns>
                    <asp:BoundField DataField="CartNumber" HeaderText="Cart #" HeaderStyle-CssClass="px-6 py-3" ItemStyle-CssClass="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900" />
                    <asp:BoundField DataField="FullName" HeaderText="User" HeaderStyle-CssClass="px-6 py-3" ItemStyle-CssClass="px-6 py-4 whitespace-nowrap text-sm text-gray-700" />
                    <asp:BoundField DataField="CheckOutTime" HeaderText="Out" DataFormatString="{0:g}" HeaderStyle-CssClass="px-6 py-3" ItemStyle-CssClass="px-6 py-4 whitespace-nowrap text-sm text-gray-500" />
                    <asp:BoundField DataField="CheckInTime" HeaderText="In" DataFormatString="{0:g}" HeaderStyle-CssClass="px-6 py-3" ItemStyle-CssClass="px-6 py-4 whitespace-nowrap text-sm text-gray-500" />
                    <asp:BoundField DataField="DurationMinutes" HeaderText="Duration (Min)" HeaderStyle-CssClass="px-6 py-3" ItemStyle-CssClass="px-6 py-4 whitespace-nowrap text-sm text-gray-500" />
                </Columns>
            </asp:GridView>
        </div>
    </div>

</asp:Content>