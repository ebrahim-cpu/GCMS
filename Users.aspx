<%@ Page Title="User Management" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Users.aspx.cs" Inherits="GCMS.Users" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="PageTitle" runat="server">
    User & Staff Management
</asp:Content>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    
    <div class="bg-white rounded-lg shadow-md p-6">
        <div class="flex justify-between items-center mb-6">
            <h3 class="text-xl font-bold text-gray-800">User Directory</h3>
            <button type="button" class="bg-indigo-600 hover:bg-indigo-700 text-white font-bold py-2 px-4 rounded flex items-center shadow transition" onclick="openModal('pnlUserModal', 'Add')">
                <span class="mr-2">+</span> Add New User
            </button>
        </div>

        <div class="overflow-x-auto">
            <asp:GridView ID="gvUsers" runat="server" AutoGenerateColumns="False" 
                CssClass="min-w-full divide-y divide-gray-200" 
                HeaderStyle-CssClass="bg-gray-50 text-left text-xs font-medium text-gray-500 uppercase tracking-wider"
                RowStyle-CssClass="bg-white hover:bg-gray-50 transition"
                GridLines="None"
                OnRowCommand="gvUsers_RowCommand" OnRowDataBound="gvUsers_RowDataBound">
                <Columns>
                    <asp:BoundField DataField="FullName" HeaderText="Name" HeaderStyle-CssClass="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider" ItemStyle-CssClass="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900" />
                    
                    <asp:TemplateField HeaderText="Role" HeaderStyle-CssClass="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                        <ItemTemplate>
                            <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-blue-100 text-blue-800">
                                <%# Eval("Role") %>
                            </span>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:BoundField DataField="BadgeID" HeaderText="Badge ID" HeaderStyle-CssClass="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider" ItemStyle-CssClass="px-6 py-4 whitespace-nowrap text-sm text-gray-500" />
                    
                    <asp:TemplateField HeaderText="Status" HeaderStyle-CssClass="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                        <ItemTemplate>
                            <span id="statusBadge" runat="server" class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full">
                                <%# Convert.ToBoolean(Eval("IsActive")) ? "Active" : "Inactive" %>
                            </span>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Actions" HeaderStyle-CssClass="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">
                        <ItemStyle CssClass="px-6 py-4 whitespace-nowrap text-right text-sm font-medium" />
                        <ItemTemplate>
                            <div class="flex justify-end space-x-2">
                                <asp:LinkButton ID="btnEdit" runat="server" CommandName="EditUser" CommandArgument='<%# Eval("UserID") %>' CssClass="text-blue-600 hover:text-blue-900 bg-blue-50 px-2 py-1 rounded">Edit</asp:LinkButton>
                                <asp:LinkButton ID="btnDelete" runat="server" CommandName="DeleteUser" CommandArgument='<%# Eval("UserID") %>' CssClass="text-red-600 hover:text-red-900 bg-red-50 px-2 py-1 rounded" OnClientClick="return confirm('Are you sure? This will delete the user and all their files.');">Delete</asp:LinkButton>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>

    <!-- === MODAL: ADD/EDIT USER === -->
    <asp:Panel ID="pnlUserModal" runat="server" ClientIDMode="Static" style="display:none;" CssClass="fixed inset-0 z-50 overflow-y-auto bg-gray-900 bg-opacity-50 flex justify-center items-start pt-10 pb-10">
        <div class="bg-white rounded-lg shadow-xl w-full max-w-lg p-6 modal-animate relative my-auto md:my-0">
            <button type="button" onclick="closeModal('pnlUserModal')" class="absolute top-4 right-4 text-gray-400 hover:text-gray-600 z-10">
                <svg class="h-6 w-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path></svg>
            </button>
            
            <h2 id="modalTitle" class="text-xl font-bold text-gray-800 mb-4">Manage User</h2>
            
            <asp:HiddenField ID="hdnEditUserID" runat="server" Value="0" />
            
            <div class="space-y-4">
                <!-- Basic Info -->
                <div class="bg-gray-50 p-4 rounded-md border border-gray-200">
                    <h4 class="font-semibold text-sm text-gray-500 uppercase mb-3">User Details</h4>
                    <div class="space-y-3">
                        <div>
                            <label class="block text-sm font-medium text-gray-700">Full Name</label>
                            <asp:TextBox ID="txtFullName" runat="server" CssClass="mt-1 block w-full rounded-md border-gray-300 border p-2 shadow-sm focus:border-indigo-500 focus:ring-indigo-500" placeholder="e.g., John Doe"></asp:TextBox>
                        </div>
                        <div class="grid grid-cols-2 gap-4">
                            <div>
                                <label class="block text-sm font-medium text-gray-700">Role</label>
                                <asp:DropDownList ID="ddlRole" runat="server" CssClass="mt-1 block w-full rounded-md border-gray-300 border p-2 shadow-sm focus:border-indigo-500 focus:ring-indigo-500">
                                    <asp:ListItem Value="Member">Member</asp:ListItem>
                                    <asp:ListItem Value="Staff">Staff</asp:ListItem>
                                    <asp:ListItem Value="Admin">Admin</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div>
                                <label class="block text-sm font-medium text-gray-700">Badge ID</label>
                                <asp:TextBox ID="txtBadgeID" runat="server" CssClass="mt-1 block w-full rounded-md border-gray-300 border p-2 shadow-sm focus:border-indigo-500 focus:ring-indigo-500" placeholder="e.g., MEM001"></asp:TextBox>
                            </div>
                        </div>
                        <div class="flex items-center mt-2">
                            <asp:CheckBox ID="chkIsActive" runat="server" Checked="true" CssClass="h-4 w-4 text-indigo-600 focus:ring-indigo-500 border-gray-300 rounded" />
                            <label for="<%= chkIsActive.ClientID %>" class="ml-2 block text-sm text-gray-900">Active User</label>
                        </div>
                    </div>
                </div>

                <!-- Attachments Section -->
                <div class="bg-gray-50 p-4 rounded-md border border-gray-200">
                    <h4 class="font-semibold text-sm text-gray-500 uppercase mb-3">Documents & Attachments</h4>
                    
                    <div class="flex items-center gap-2 mb-4">
                        <asp:FileUpload ID="fuUserModal" runat="server" CssClass="block w-full text-sm text-gray-500 file:mr-4 file:py-2 file:px-4 file:rounded-full file:border-0 file:text-xs file:font-semibold file:bg-indigo-50 file:text-indigo-700 hover:file:bg-indigo-100" />
                    </div>

                    <div class="max-h-32 overflow-y-auto">
                        <asp:GridView ID="gvUserFiles" runat="server" AutoGenerateColumns="False" 
                            CssClass="min-w-full divide-y divide-gray-200 bg-white" 
                            GridLines="None"
                            ShowHeader="false"
                            EmptyDataText="No documents attached." EmptyDataRowStyle-CssClass="p-2 text-xs text-gray-400 italic"
                            OnRowCommand="gvUserFiles_RowCommand">
                            <Columns>
                                <asp:TemplateField ItemStyle-CssClass="px-3 py-2 text-sm text-gray-700">
                                    <ItemTemplate>
                                        <a href='<%# "/UserFiles/" + hdnEditUserID.Value + "/" + Eval("Name") %>' target="_blank" class="hover:underline text-blue-600 flex items-center">
                                            <svg class="w-4 h-4 mr-1 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path></svg>
                                            <%# Eval("Name") %>
                                        </a>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField ItemStyle-CssClass="px-3 py-2 text-right">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="btnDelFile" runat="server" CommandName="DeleteFile" CommandArgument='<%# Eval("Name") %>' CssClass="text-red-400 hover:text-red-600 font-bold text-lg" OnClientClick="return confirm('Delete document?');">&times;</asp:LinkButton>
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                        </asp:GridView>
                    </div>
                    <p class="text-xs text-gray-400 mt-2">Note: New files are uploaded when you click "Save User".</p>
                </div>
            </div>

            <div class="mt-6 flex justify-end space-x-3">
                <button type="button" onclick="closeModal('pnlUserModal')" class="bg-white py-2 px-4 border border-gray-300 rounded-md shadow-sm text-sm font-medium text-gray-700 hover:bg-gray-50 focus:outline-none">Cancel</button>
                <asp:Button ID="btnSaveUser" runat="server" Text="Save User" CssClass="inline-flex justify-center py-2 px-4 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-indigo-600 hover:bg-indigo-700 focus:outline-none cursor-pointer" OnClick="btnSaveUser_Click" />
            </div>
        </div>
    </asp:Panel>

    <script>
        function openModal(id, mode) {
            var el = document.getElementById(id);
            if (el) {
                el.style.display = 'flex';
                if (mode === 'Add') {
                    document.getElementById('modalTitle').innerText = 'Add New User';
                    document.getElementById('<%= hdnEditUserID.ClientID %>').value = '0';
                    document.getElementById('<%= txtFullName.ClientID %>').value = '';
                    document.getElementById('<%= txtBadgeID.ClientID %>').value = '';
                    document.getElementById('<%= chkIsActive.ClientID %>').checked = true;
                    
                    var grid = document.getElementById('<%= gvUserFiles.ClientID %>');
                    if(grid) grid.style.display = 'none';
                }
            }
        }
        
        function closeModal(id) {
            var el = document.getElementById(id);
            if(el) el.style.display = 'none';
        }
    </script>
</asp:Content>