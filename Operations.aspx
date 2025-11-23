<%@ Page Title="Fleet Operations" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Operations.aspx.cs" Inherits="GCMS.Operations" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="PageTitle" runat="server">
    Fleet Operations & Management
</asp:Content>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    
    <!-- Top Section: Daily Operations -->
    <div class="grid grid-cols-1 md:grid-cols-2 gap-6 mb-8">
        <!-- Check Out Card -->
        <div class="bg-white rounded-lg shadow-md p-6 border-t-4 border-blue-500">
            <h3 class="text-lg font-bold text-gray-700 mb-4 flex items-center">
                <span class="bg-blue-100 text-blue-600 p-2 rounded-full mr-2">OUT</span> Check Out Cart
            </h3>
            <asp:Panel ID="pnlCheckOut" runat="server" CssClass="space-y-4">
                <div>
                    <label class="block text-sm font-medium text-gray-700">Available Cart</label>
                    <asp:DropDownList ID="ddlAvailableCarts" runat="server" CssClass="mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-blue-500 focus:ring focus:ring-blue-200 p-2 border" DataTextField="CartNumber" DataValueField="CartID"></asp:DropDownList>
                    <p class="text-xs text-gray-400 mt-1">Carts marked <span class="text-red-500 font-bold">(!)</span> have not finished resting.</p>
                </div>
                <div>
                    <label class="block text-sm font-medium text-gray-700">Select User</label>
                    <asp:DropDownList ID="ddlUsers" runat="server" CssClass="mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-blue-500 focus:ring focus:ring-blue-200 p-2 border" DataTextField="FullName" DataValueField="UserID"></asp:DropDownList>
                </div>
                <div class="flex flex-col pt-2">
                    <asp:Button ID="btnCheckOut" runat="server" Text="Check Out" CssClass="bg-blue-600 hover:bg-blue-700 text-white font-bold py-2 px-4 rounded transition cursor-pointer w-full md:w-auto self-start" OnClick="btnCheckOut_Click" />
                    <asp:Label ID="lblMsgOut" runat="server" CssClass="text-sm font-semibold mt-2"></asp:Label>
                </div>
            </asp:Panel>
        </div>

        <!-- Check In Card -->
        <div class="bg-white rounded-lg shadow-md p-6 border-t-4 border-green-500">
            <h3 class="text-lg font-bold text-gray-700 mb-4 flex items-center">
                <span class="bg-green-100 text-green-600 p-2 rounded-full mr-2">IN</span> Return Cart
            </h3>
            <asp:Panel ID="pnlCheckIn" runat="server" CssClass="space-y-4">
                <div>
                    <label class="block text-sm font-medium text-gray-700">Rented Cart</label>
                    <asp:DropDownList ID="ddlRentedCarts" runat="server" CssClass="mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-green-500 focus:ring focus:ring-green-200 p-2 border" DataTextField="CartDisplay" DataValueField="CartID"></asp:DropDownList>
                </div>
                <div class="flex flex-col pt-10"> 
                    <asp:Button ID="btnCheckIn" runat="server" Text="Return Cart" CssClass="bg-green-600 hover:bg-green-700 text-white font-bold py-2 px-4 rounded transition cursor-pointer w-full md:w-auto self-start" OnClick="btnCheckIn_Click" />
                    <asp:Label ID="lblMsgIn" runat="server" CssClass="text-sm font-semibold mt-2 text-green-600"></asp:Label>
                </div>
            </asp:Panel>
        </div>
    </div>

    <!-- Bottom Section: Fleet CRUD -->
    <div class="bg-white rounded-lg shadow-md p-6">
        <div class="flex justify-between items-center mb-6">
            <h3 class="text-xl font-bold text-gray-800">Fleet Inventory</h3>
            <button type="button" class="bg-indigo-600 hover:bg-indigo-700 text-white font-bold py-2 px-4 rounded flex items-center shadow transition" onclick="openModal('pnlCartModal', 'Add')">
                <span class="mr-2">+</span> Add New Cart
            </button>
        </div>

        <div class="overflow-x-auto">
            <asp:GridView ID="gvCarts" runat="server" AutoGenerateColumns="False" 
                CssClass="min-w-full divide-y divide-gray-200" 
                HeaderStyle-CssClass="bg-gray-50 text-left text-xs font-medium text-gray-500 uppercase tracking-wider"
                RowStyle-CssClass="bg-white hover:bg-gray-50 transition"
                GridLines="None"
                OnRowCommand="gvCarts_RowCommand" OnRowDataBound="gvCarts_RowDataBound">
                <Columns>
                    <asp:BoundField DataField="CartNumber" HeaderText="Cart #" HeaderStyle-CssClass="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider" ItemStyle-CssClass="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900" />
                    
                    <asp:TemplateField HeaderText="Status" HeaderStyle-CssClass="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                        <ItemTemplate>
                            <span class="badge" id="statusBadge" runat="server"><%# Eval("Status") %></span>
                            <asp:Label ID="lblResting" runat="server" Visible="false" CssClass="ml-2 text-xs text-red-600 font-bold border border-red-200 bg-red-50 px-2 py-0.5 rounded">Needs Rest</asp:Label>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:BoundField DataField="TotalHours" HeaderText="Hours" HeaderStyle-CssClass="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider" ItemStyle-CssClass="px-6 py-4 whitespace-nowrap text-sm text-gray-500" />
                    <asp:BoundField DataField="NextServiceDueHours" HeaderText="Svc Due" HeaderStyle-CssClass="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider" ItemStyle-CssClass="px-6 py-4 whitespace-nowrap text-sm text-gray-500" />
                    <asp:BoundField DataField="RestHoursRequired" HeaderText="Req. Rest" HeaderStyle-CssClass="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider" ItemStyle-CssClass="px-6 py-4 whitespace-nowrap text-sm text-gray-500" />
                    
                    <asp:TemplateField HeaderText="Current User" HeaderStyle-CssClass="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                        <ItemTemplate>
                            <div class="text-sm text-gray-900"><%# Eval("CurrentUser") %></div>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Actions" HeaderStyle-CssClass="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">
                        <ItemStyle CssClass="px-6 py-4 whitespace-nowrap text-right text-sm font-medium" />
                        <ItemTemplate>
                            <div class="flex justify-end space-x-2">
                                <asp:LinkButton ID="btnEdit" runat="server" CommandName="EditCart" CommandArgument='<%# Eval("CartID") %>' CssClass="text-blue-600 hover:text-blue-900 bg-blue-50 px-2 py-1 rounded">Edit</asp:LinkButton>
                                <asp:LinkButton ID="btnDelete" runat="server" CommandName="DeleteCart" CommandArgument='<%# Eval("CartID") %>' CssClass="text-red-600 hover:text-red-900 bg-red-50 px-2 py-1 rounded" OnClientClick="return confirm('Are you sure? This will delete logs and files associated with this cart.');">Delete</asp:LinkButton>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>

    <!-- === MODAL: ADD/EDIT CART === -->
    <asp:Panel ID="pnlCartModal" runat="server" ClientIDMode="Static" style="display:none;" CssClass="fixed inset-0 z-50 overflow-y-auto bg-gray-900 bg-opacity-50 flex justify-center items-start pt-10 pb-10">
        <div class="bg-white rounded-lg shadow-xl w-full max-w-lg p-6 modal-animate relative my-auto md:my-0">
            <button type="button" onclick="closeModal('pnlCartModal')" class="absolute top-4 right-4 text-gray-400 hover:text-gray-600">
                <svg class="h-6 w-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path></svg>
            </button>
            
            <h2 id="modalTitle" class="text-xl font-bold text-gray-800 mb-4">Manage Cart</h2>
            
            <asp:HiddenField ID="hdnEditCartID" runat="server" Value="0" />
            
            <div class="space-y-4">
                <!-- Details -->
                <div class="bg-gray-50 p-4 rounded-md border border-gray-200">
                    <h4 class="font-semibold text-sm text-gray-500 uppercase mb-3">Details</h4>
                    <div class="space-y-3">
                        <div>
                            <label class="block text-sm font-medium text-gray-700">Cart Number</label>
                            <asp:TextBox ID="txtCartNumber" runat="server" CssClass="mt-1 block w-full rounded-md border-gray-300 border p-2 shadow-sm focus:border-indigo-500 focus:ring-indigo-500" placeholder="e.g., GC-01"></asp:TextBox>
                        </div>
                        <div class="grid grid-cols-3 gap-4">
                            <div>
                                <label class="block text-sm font-medium text-gray-700">Total Hrs</label>
                                <asp:TextBox ID="txtCartHours" runat="server" CssClass="mt-1 block w-full rounded-md border-gray-300 border p-2 shadow-sm focus:border-indigo-500 focus:ring-indigo-500" TextMode="Number" Step="0.1"></asp:TextBox>
                            </div>
                            <div>
                                <label class="block text-sm font-medium text-gray-700">Svc Due</label>
                                <asp:TextBox ID="txtServiceDue" runat="server" CssClass="mt-1 block w-full rounded-md border-gray-300 border p-2 shadow-sm focus:border-indigo-500 focus:ring-indigo-500" TextMode="Number"></asp:TextBox>
                            </div>
                            <div>
                                <label class="block text-sm font-medium text-gray-700">Rest (Hrs)</label>
                                <asp:TextBox ID="txtRestHours" runat="server" CssClass="mt-1 block w-full rounded-md border-gray-300 border p-2 shadow-sm focus:border-indigo-500 focus:ring-indigo-500" TextMode="Number" Step="0.5"></asp:TextBox>
                            </div>
                        </div>
                        <div>
                            <label class="block text-sm font-medium text-gray-700">Status</label>
                            <asp:DropDownList ID="ddlCartStatus" runat="server" CssClass="mt-1 block w-full rounded-md border-gray-300 border p-2 shadow-sm focus:border-indigo-500 focus:ring-indigo-500">
                                <asp:ListItem Value="Available">Available</asp:ListItem>
                                <asp:ListItem Value="InUse">In Use</asp:ListItem>
                                <asp:ListItem Value="Maintenance">Maintenance</asp:ListItem>
                                <asp:ListItem Value="Disabled">Disabled</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div>
                            <label class="block text-sm font-medium text-gray-700">Purchase Date</label>
                            <asp:TextBox ID="txtPurchaseDate" runat="server" CssClass="mt-1 block w-full rounded-md border-gray-300 border p-2 shadow-sm focus:border-indigo-500 focus:ring-indigo-500" TextMode="Date"></asp:TextBox>
                        </div>
                    </div>
                </div>

                <!-- Attachments -->
                <div class="bg-gray-50 p-4 rounded-md border border-gray-200">
                    <h4 class="font-semibold text-sm text-gray-500 uppercase mb-3">Attachments</h4>
                    <div class="flex items-center gap-2 mb-4">
                        <asp:FileUpload ID="fuCartModal" runat="server" CssClass="block w-full text-sm text-gray-500 file:mr-4 file:py-2 file:px-4 file:rounded-full file:border-0 file:text-xs file:font-semibold file:bg-indigo-50 file:text-indigo-700 hover:file:bg-indigo-100" />
                    </div>
                    <div class="max-h-32 overflow-y-auto">
                        <asp:GridView ID="gvEditFiles" runat="server" AutoGenerateColumns="False" 
                            CssClass="min-w-full divide-y divide-gray-200 bg-white" 
                            GridLines="None" ShowHeader="false"
                            EmptyDataText="No files attached." EmptyDataRowStyle-CssClass="p-2 text-xs text-gray-400 italic"
                            OnRowCommand="gvEditFiles_RowCommand">
                            <Columns>
                                <asp:TemplateField ItemStyle-CssClass="px-3 py-2 text-sm text-gray-700">
                                    <ItemTemplate>
                                        <a href='<%# "/CartFiles/" + hdnEditCartID.Value + "/" + Eval("Name") %>' target="_blank" class="hover:underline text-blue-600 flex items-center">
                                            <svg class="w-4 h-4 mr-1 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.172 7l-6.586 6.586a2 2 0 102.828 2.828l6.414-6.586a4 4 0 00-5.656-5.656l-6.415 6.585a6 6 0 108.486 8.486L20.5 13"></path></svg>
                                            <%# Eval("Name") %>
                                        </a>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField ItemStyle-CssClass="px-3 py-2 text-right">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="btnDelFile" runat="server" CommandName="DeleteFile" CommandArgument='<%# Eval("Name") %>' CssClass="text-red-400 hover:text-red-600 font-bold text-lg" OnClientClick="return confirm('Delete attachment?');">&times;</asp:LinkButton>
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>
            </div>

            <div class="mt-6 flex justify-end space-x-3">
                <button type="button" onclick="closeModal('pnlCartModal')" class="bg-white py-2 px-4 border border-gray-300 rounded-md shadow-sm text-sm font-medium text-gray-700 hover:bg-gray-50 focus:outline-none">Cancel</button>
                <asp:Button ID="btnSaveCart" runat="server" Text="Save Cart" CssClass="inline-flex justify-center py-2 px-4 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-indigo-600 hover:bg-indigo-700 focus:outline-none cursor-pointer" OnClick="btnSaveCart_Click" />
            </div>
        </div>
    </asp:Panel>

    <script>
        function openModal(id, mode) {
            var el = document.getElementById(id);
            if (el) {
                el.style.display = 'flex';
                if (mode === 'Add') {
                    document.getElementById('modalTitle').innerText = 'Add New Cart';
                    document.getElementById('<%= hdnEditCartID.ClientID %>').value = '0';
                    document.getElementById('<%= txtCartNumber.ClientID %>').value = '';
                    document.getElementById('<%= txtCartHours.ClientID %>').value = '0';
                    document.getElementById('<%= txtServiceDue.ClientID %>').value = '100';
                    document.getElementById('<%= txtRestHours.ClientID %>').value = '0';
                    var grid = document.getElementById('<%= gvEditFiles.ClientID %>');
                    if (grid) grid.style.display = 'none';
                }
            }
        }
        function closeModal(id) {
            var el = document.getElementById(id);
            if (el) el.style.display = 'none';
        }
    </script>
</asp:Content>