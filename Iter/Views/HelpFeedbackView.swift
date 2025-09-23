import SwiftUI

struct HelpFeedbackView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var selectedTab = 0
    @State private var feedbackText = ""
    @State private var showFeedbackAlert = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 顶部标签切换
                Picker("选项", selection: $selectedTab) {
                    Text("帮助").tag(0)
                    Text("反馈").tag(1)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                
                // 内容区域
                if selectedTab == 0 {
                    HelpContentView()
                } else {
                    FeedbackContentView(
                        feedbackText: $feedbackText,
                        showAlert: $showFeedbackAlert
                    )
                }
                
                Spacer()
            }
            .navigationTitle("帮助与反馈")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("完成") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
        .alert(isPresented: $showFeedbackAlert) {
            Alert(
                title: Text("反馈已提交"),
                message: Text("感谢您的反馈，我们会认真考虑您的建议！"),
                dismissButton: .default(Text("确定")) {
                    feedbackText = ""
                }
            )
        }
    }
}

struct HelpContentView: View {
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                // 常见问题
                VStack(alignment: .leading, spacing: 12) {
                    Text("常见问题")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.horizontal)
                    
                    FAQItem(
                        question: "如何创建新的行程？",
                        answer: "点击底部导航栏的"+"按钮，选择行程模板或自定义创建，填写行程信息即可。"
                    )
                    
                    FAQItem(
                        question: "如何编辑已有的任务？",
                        answer: "在行程详情页面中，点击任务卡片即可进入编辑模式，修改任务信息。"
                    )
                    
                    FAQItem(
                        question: "如何删除行程？",
                        answer: "在行程列表中长按行程卡片，选择删除选项，或在行程详情页面的设置中删除。"
                    )
                    
                    FAQItem(
                        question: "数据会同步到云端吗？",
                        answer: "目前数据存储在本地，未来版本将支持云端同步功能。"
                    )
                    
                    FAQItem(
                        question: "如何修改个人信息？",
                        answer: "进入个人中心，点击\"个人信息\"即可编辑用户名和邮箱等信息。"
                    )
                }
                
                Divider()
                    .padding(.horizontal)
                
                // 联系我们
                VStack(alignment: .leading, spacing: 12) {
                    Text("联系我们")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.horizontal)
                    
                    ContactItem(
                        icon: "envelope",
                        title: "邮箱支持",
                        subtitle: "support@iter.app",
                        action: {
                            // 打开邮件应用
                            if let url = URL(string: "mailto:support@iter.app") {
                                UIApplication.shared.open(url)
                            }
                        }
                    )
                    
                    ContactItem(
                        icon: "message",
                        title: "在线客服",
                        subtitle: "工作日 9:00-18:00",
                        action: {
                            // 打开在线客服
                        }
                    )
                    
                    ContactItem(
                        icon: "globe",
                        title: "官方网站",
                        subtitle: "www.iter.app",
                        action: {
                            // 打开官网
                            if let url = URL(string: "https://www.iter.app") {
                                UIApplication.shared.open(url)
                            }
                        }
                    )
                }
            }
            .padding(.vertical)
        }
    }
}

struct FeedbackContentView: View {
    @Binding var feedbackText: String
    @Binding var showAlert: Bool
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("我们重视您的意见")
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding(.horizontal)
                
                Text("请告诉我们您的使用体验、遇到的问题或改进建议，帮助我们做得更好。")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("您的反馈")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    TextEditor(text: $feedbackText)
                        .frame(minHeight: 150)
                        .padding(12)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                        .padding(.horizontal)
                }
                
                Button(action: {
                    submitFeedback()
                }) {
                    Text("提交反馈")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.8)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                        .padding(.horizontal)
                }
                .disabled(feedbackText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(feedbackText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.6 : 1.0)
            }
            .padding(.vertical)
        }
    }
    
    private func submitFeedback() {
        // 这里可以添加提交反馈的网络请求
        showAlert = true
    }
}

struct FAQItem: View {
    let question: String
    let answer: String
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    isExpanded.toggle()
                }
            }) {
                HStack {
                    Text(question)
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
                .padding()
                .background(Color.gray.opacity(0.05))
                .cornerRadius(12)
            }
            
            if isExpanded {
                Text(answer)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .padding()
                    .background(Color.blue.opacity(0.05))
                    .cornerRadius(12)
                    .padding(.top, 4)
            }
        }
        .padding(.horizontal)
    }
}

struct ContactItem: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                    .font(.title2)
                    .frame(width: 30)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
            .padding()
            .background(Color.gray.opacity(0.05))
            .cornerRadius(12)
            .padding(.horizontal)
        }
    }
}

struct HelpFeedbackView_Previews: PreviewProvider {
    static var previews: some View {
        HelpFeedbackView()
    }
}
