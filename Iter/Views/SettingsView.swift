import SwiftUI

struct SettingsView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var notificationsEnabled = true
    @State private var darkModeEnabled = false
    @State private var autoSyncEnabled = true
    @State private var showDeleteAccountAlert = false
    
    var body: some View {
        NavigationView {
            Form {
                // 通知设置
                Section(header: Text("通知设置")) {
                    HStack {
                        Image(systemName: "bell")
                            .foregroundColor(.blue)
                            .font(.title2)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("推送通知")
                                .font(.body)
                            Text("接收行程提醒和任务通知")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Toggle("", isOn: $notificationsEnabled)
                    }
                    .padding(.vertical, 4)
                }
                
                // 外观设置
                Section(header: Text("外观设置")) {
                    HStack {
                        Image(systemName: "moon")
                            .foregroundColor(.blue)
                            .font(.title2)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("深色模式")
                                .font(.body)
                            Text("使用深色主题界面")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Toggle("", isOn: $darkModeEnabled)
                    }
                    .padding(.vertical, 4)
                }
                
                // 数据设置
                Section(header: Text("数据设置")) {
                    HStack {
                        Image(systemName: "icloud")
                            .foregroundColor(.blue)
                            .font(.title2)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("自动同步")
                                .font(.body)
                            Text("自动同步数据到云端")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Toggle("", isOn: $autoSyncEnabled)
                    }
                    .padding(.vertical, 4)
                    
                    Button(action: {
                        // 清除缓存
                    }) {
                        HStack {
                            Image(systemName: "trash")
                                .foregroundColor(.orange)
                                .font(.title2)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("清除缓存")
                                    .font(.body)
                                    .foregroundColor(.primary)
                                Text("清除应用缓存数据")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                // 关于应用
                Section(header: Text("关于")) {
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundColor(.blue)
                            .font(.title2)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("版本信息")
                                .font(.body)
                            Text("Iter v1.0.0")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    .padding(.vertical, 4)
                    
                    Button(action: {
                        // 隐私政策
                    }) {
                        HStack {
                            Image(systemName: "doc.text")
                                .foregroundColor(.blue)
                                .font(.title2)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("隐私政策")
                                    .font(.body)
                                    .foregroundColor(.primary)
                                Text("查看隐私政策条款")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                    }
                    .padding(.vertical, 4)
                    
                    Button(action: {
                        // 服务条款
                    }) {
                        HStack {
                            Image(systemName: "doc.plaintext")
                                .foregroundColor(.blue)
                                .font(.title2)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("服务条款")
                                    .font(.body)
                                    .foregroundColor(.primary)
                                Text("查看服务使用条款")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                // 危险操作
                Section(header: Text("账户管理")) {
                    Button(action: {
                        showDeleteAccountAlert = true
                    }) {
                        HStack {
                            Image(systemName: "exclamationmark.triangle")
                                .foregroundColor(.red)
                                .font(.title2)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("删除账户")
                                    .font(.body)
                                    .foregroundColor(.red)
                                Text("永久删除账户和所有数据")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("完成") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
        .alert(isPresented: $showDeleteAccountAlert) {
            Alert(
                title: Text("删除账户"),
                message: Text("此操作将永久删除您的账户和所有数据，且无法恢复。确定要继续吗？"),
                primaryButton: .destructive(Text("删除")) {
                    // 删除账户逻辑
                },
                secondaryButton: .cancel(Text("取消"))
            )
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}