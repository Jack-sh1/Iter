import SwiftUI

struct UserProfileEditView: View {
    @StateObject private var userStore = UserStore.shared
    @Environment(\.presentationMode) var presentationMode
    
    @State private var username: String = ""
    @State private var email: String = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("基本信息")) {
                    HStack {
                        Image(systemName: "person.circle")
                            .foregroundColor(.blue)
                            .font(.title2)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("用户名")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            TextField("请输入用户名", text: $username)
                                .textFieldStyle(PlainTextFieldStyle())
                        }
                    }
                    .padding(.vertical, 8)
                    
                    HStack {
                        Image(systemName: "envelope")
                            .foregroundColor(.blue)
                            .font(.title2)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("邮箱")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            TextField("请输入邮箱", text: $email)
                                .textFieldStyle(PlainTextFieldStyle())
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                Section(header: Text("账户信息")) {
                    HStack {
                        Image(systemName: "calendar")
                            .foregroundColor(.blue)
                            .font(.title2)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("注册时间")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("2024年1月1日")
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle("编辑个人信息")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("取消") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("保存") {
                    saveProfile()
                }
                .fontWeight(.semibold)
            )
        }
        .onAppear {
            loadUserData()
        }
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("提示"),
                message: Text(alertMessage),
                dismissButton: .default(Text("确定"))
            )
        }
    }
    
    private func loadUserData() {
        if let user = userStore.currentUser {
            username = user.username
            email = user.email
        }
    }
    
    private func saveProfile() {
        guard !username.isEmpty else {
            alertMessage = "用户名不能为空"
            showAlert = true
            return
        }
        
        guard !email.isEmpty else {
            alertMessage = "邮箱不能为空"
            showAlert = true
            return
        }
        
        guard email.contains("@") else {
            alertMessage = "请输入有效的邮箱地址"
            showAlert = true
            return
        }
        
        // 更新用户信息
        userStore.updateUser(username: username, email: email)
        
        alertMessage = "个人信息已更新"
        showAlert = true
        
        // 延迟关闭页面
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            presentationMode.wrappedValue.dismiss()
        }
    }
}

struct UserProfileEditView_Previews: PreviewProvider {
    static var previews: some View {
        UserProfileEditView()
    }
}