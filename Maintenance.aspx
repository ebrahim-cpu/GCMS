<%@ Page Title="Maintenance" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Maintenance.aspx.cs" Inherits="GCMS.Maintenance" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    
    <div class="bg-white rounded-lg shadow-md p-6">
        <div class="flex justify-between items-center mb-6">
            <h3 class="text-xl font-bold text-gray-800">Maintenance Log</h3>
            <button type="button" class="bg-red-600 hover:bg-red-700 text-white font-bold py-2 px-4 rounded flex items-center shadow transition" onclick="openModal('pnlMaintModal', 'Add')">
                <span class="mr-2">+</span> Log Service
            </button>
        </div>

        <div class="overflow-x-auto">
            <asp:GridView ID="gvMaint" runat="server" AutoGenerateColumns="False" 
                CssClass="min-w-full divide-y divide-gray-200" 
                HeaderStyle-CssClass="bg-gray-50 text-left text-xs font-medium text-gray-500 uppercase tracking-wider"
                RowStyle-CssClass="bg-white hover:bg-gray-50 transition"
                GridLines="None"
                OnRowCommand="gvMaint_RowCommand">
                <Columns>
                    <asp:BoundField DataField="ServiceDate" HeaderText="Date" DataFormatString="{0:d}" HeaderStyle-CssClass="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider" ItemStyle-CssClass="px-6 py-4 whitespace-nowrap text-sm text-gray-900" />
                    <asp:BoundField DataField="CartNumber" HeaderText="Cart" HeaderStyle-CssClass="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider" ItemStyle-CssClass="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900" />
                    
                    <asp:TemplateField HeaderText="Type" HeaderStyle-CssClass="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                        <ItemTemplate>
                            <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-yellow-100 text-yellow-800">
                                <%# Eval("ServiceType") %>
                            </span>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:BoundField DataField="Description" HeaderText="Description" HeaderStyle-CssClass="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider" ItemStyle-CssClass="px-6 py-4 text-sm text-gray-500 max-w-xs truncate" />
                    <asp:BoundField DataField="Cost" HeaderText="Cost" DataFormatString="{0:C}" HeaderStyle-CssClass="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider" ItemStyle-CssClass="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900" />

                    <asp:TemplateField HeaderText="Actions" HeaderStyle-CssClass="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">
                        <ItemStyle CssClass="px-6 py-4 whitespace-nowrap text-right text-sm font-medium" />
                        <ItemTemplate>
                            <div class="flex justify-end space-x-2">
                                <asp:LinkButton ID="btnEdit" runat="server" CommandName="EditMaint" CommandArgument='<%# Eval("MaintID") %>' CssClass="text-blue-600 hover:text-blue-900 bg-blue-50 px-2 py-1 rounded">Edit</asp:LinkButton>
                                <asp:LinkButton ID="btnDelete" runat="server" CommandName="DeleteMaint" CommandArgument='<%# Eval("MaintID") %>' CssClass="text-red-600 hover:text-red-900 bg-red-50 px-2 py-1 rounded" OnClientClick="return confirm('Are you sure? This will delete the record and all attached files.');">Delete</asp:LinkButton>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>

    <!-- === MODAL: ADD/EDIT MAINTENANCE === -->
    <asp:Panel ID="pnlMaintModal" runat="server" ClientIDMode="Static" style="display:none;" CssClass="fixed inset-0 z-50 overflow-y-auto bg-gray-900 bg-opacity-50 flex justify-center items-start pt-10 pb-10">
        <div class="bg-white rounded-lg shadow-xl w-full max-w-lg p-6 modal-animate relative my-auto md:my-0">
            <button type="button" onclick="closeModal('pnlMaintModal')" class="absolute top-4 right-4 text-gray-400 hover:text-gray-600 z-10">
                <svg class="h-6 w-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path></svg>
            </button>
            
            <h2 id="modalTitle" class="text-xl font-bold text-gray-800 mb-4">Log Service</h2>
            
            <asp:HiddenField ID="hdnEditMaintID" runat="server" Value="0" />
            
            <div class="space-y-4">
                <!-- Form Fields -->
                <div class="bg-gray-50 p-4 rounded-md border border-gray-200">
                    <h4 class="font-semibold text-sm text-gray-500 uppercase mb-3">Service Details</h4>
                    <div class="space-y-3">
                        <div>
                            <label class="block text-sm font-medium text-gray-700">Select Cart</label>
                            <asp:DropDownList ID="ddlMaintCarts" runat="server" CssClass="mt-1 block w-full rounded-md border-gray-300 border p-2 shadow-sm focus:border-indigo-500 focus:ring-indigo-500" DataTextField="CartDisplay" DataValueField="CartID"></asp:DropDownList>
                        </div>
                        
                        <div class="grid grid-cols-2 gap-4">
                            <div>
                                <label class="block text-sm font-medium text-gray-700">Service Type</label>
                                <asp:DropDownList ID="ddlServiceType" runat="server" CssClass="mt-1 block w-full rounded-md border-gray-300 border p-2 shadow-sm focus:border-indigo-500 focus:ring-indigo-500">
                                    <asp:ListItem>Routine</asp:ListItem>
                                    <asp:ListItem>Repair</asp:ListItem>
                                    <asp:ListItem>Inspection</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div>
                                <label class="block text-sm font-medium text-gray-700">Cost ($)</label>
                                <asp:TextBox ID="txtCost" runat="server" CssClass="mt-1 block w-full rounded-md border-gray-300 border p-2 shadow-sm focus:border-indigo-500 focus:ring-indigo-500" TextMode="Number" Step="0.01"></asp:TextBox>
                            </div>
                        </div>

                        <div>
                            <label class="block text-sm font-medium text-gray-700">Service Date</label>
                            <asp:TextBox ID="txtServiceDate" runat="server" CssClass="mt-1 block w-full rounded-md border-gray-300 border p-2 shadow-sm focus:border-indigo-500 focus:ring-indigo-500" TextMode="Date"></asp:TextBox>
                        </div>

                        <div>
                            <label class="block text-sm font-medium text-gray-700">Description</label>
                            <asp:TextBox ID="txtDesc" runat="server" CssClass="mt-1 block w-full rounded-md border-gray-300 border p-2 shadow-sm focus:border-indigo-500 focus:ring-indigo-500" TextMode="MultiLine" Rows="3"></asp:TextBox>
                        </div>

                        <div id="divReleaseCart" class="flex items-center mt-2">
                            <asp:CheckBox ID="chkRelease" runat="server" Checked="true" CssClass="h-4 w-4 text-indigo-600 focus:ring-indigo-500 border-gray-300 rounded" />
                            <label for="<%= chkRelease.ClientID %>" class="ml-2 block text-sm text-gray-900">Release Cart back to 'Available' status?</label>
                        </div>
                    </div>
                </div>

                <!-- Attachments Section -->
                <div class="bg-gray-50 p-4 rounded-md border border-gray-200">
                    <h4 class="font-semibold text-sm text-gray-500 uppercase mb-3">Attachments</h4>
                    
                    <div class="flex items-center gap-2 mb-4">
                        <asp:FileUpload ID="fuMaintModal" runat="server" CssClass="block w-full text-sm text-gray-500 file:mr-4 file:py-2 file:px-4 file:rounded-full file:border-0 file:text-xs file:font-semibold file:bg-indigo-50 file:text-indigo-700 hover:file:bg-indigo-100" />
                    </div>

                    <div class="max-h-32 overflow-y-auto">
                        <asp:GridView ID="gvMaintFiles" runat="server" AutoGenerateColumns="False" 
                            CssClass="min-w-full divide-y divide-gray-200 bg-white" 
                            GridLines="None"
                            ShowHeader="false"
                            EmptyDataText="No attachments." EmptyDataRowStyle-CssClass="p-2 text-xs text-gray-400 italic"
                            OnRowCommand="gvMaintFiles_RowCommand">
                            <Columns>
                                <asp:TemplateField ItemStyle-CssClass="px-3 py-2 text-sm text-gray-700">
                                    <ItemTemplate>
                                        <a href='<%# "/MaintenanceFiles/" + hdnEditMaintID.Value + "/" + Eval("Name") %>' target="_blank" class="hover:underline text-blue-600 flex items-center">
                                            <svg class="w-4 h-4 mr-1 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path></svg>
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
                    <p class="text-xs text-gray-400 mt-2">Note: New files are uploaded when you click "Save Service".</p>
                </div>
            </div>

            <div class="mt-6 flex justify-end space-x-3">
                <button type="button" onclick="closeModal('pnlMaintModal')" class="bg-white py-2 px-4 border border-gray-300 rounded-md shadow-sm text-sm font-medium text-gray-700 hover:bg-gray-50 focus:outline-none">Cancel</button>
                <asp:Button ID="btnSaveMaint" runat="server" Text="Save Service" CssClass="inline-flex justify-center py-2 px-4 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-red-600 hover:bg-red-700 focus:outline-none cursor-pointer" OnClick="btnSaveMaint_Click" />
            </div>
        </div>
    </asp:Panel>

    <script>
        function openModal(id, mode) {
            var el = document.getElementById(id);
            if (el) {
                el.style.display = 'flex';
                var releaseDiv = document.getElementById('divReleaseCart');
                
                if (mode === 'Add') {
                    document.getElementById('modalTitle').innerText = 'Log Service';
                    document.getElementById('<%= hdnEditMaintID.ClientID %>').value = '0';
                    document.getElementById('<%= txtCost.ClientID %>').value = '';
                    document.getElementById('<%= txtDesc.ClientID %>').value = '';
                    // Default date to today
                    var today = new Date().toISOString().split('T')[0];
                    document.getElementById('<%= txtServiceDate.ClientID %>').value = today;
                    
                    if(releaseDiv) releaseDiv.style.display = 'flex';
                    
                    var grid = document.getElementById('<%= gvMaintFiles.ClientID %>');
                    if (grid) grid.style.display = 'none';
                }
                else {
                    document.getElementById('modalTitle').innerText = 'Edit Service Record';
                    if (releaseDiv) releaseDiv.style.display = 'none'; // Hide cart release logic on edit to avoid accidents
                }
            }
        }

        function closeModal(id) {
            var el = document.getElementById(id);
            if (el) el.style.display = 'none';
        }
    </script>
</asp:Content>