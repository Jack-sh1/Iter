import SwiftUI

struct RegisterView: View {
    @StateObject private var userStore = UserStore.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var username: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var showPassword: Bool = false
    @State private var showConfirmPassword: Bool = false
    @State private var agreedToTerms: Bool = false
    @State private var showLoginView: Bool = false
    
    private var isFormValid: Bool {
        !username.isEmpty &&
        !email.isEmpty &&
        !password.isEmpty &&
        !confirmPassword.isEmpty &&
        password == confirmPassword &&
        password.count >= 6 &&
        agreedToTerms
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 32) {
                    HeaderView()
                    FormView(
                        username: $username,
                        email: $email,
                        password: $password,
                        confirmPassword: $confirmPassword,
                        showPassword: $showPassword,
                        showConfirmPassword: $showConfirmPassword,
                        agreedToTerms: $agreedToTerms
                    )
                    ErrorView(errorMessage: userStore.errorMessage)
                    ButtonsView(
                        isFormValid: isFormValid,
                        isLoading: userStore.isLoading,
                        onRegister: handleRegister,
                        onShowLogin: { showLoginView = true }
                    )
                    Spacer(minLength: 40)
                }
                .padding(.bottom, 20)
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                }
            }
        }
        .sheet(isPresented: $showLoginView) {
            LoginView()
        }
        .onAppear {
            userStore.clearError()
        }
    }
    
    private func handleRegister() {
        _Concurrency.Task {
            let success = await userStore.register(username: username, email: email, password: password)
            if success {
                dismiss()
            }
        }
    }
}

struct HeaderView: View {
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.blue.opacity(0.2), Color.blue.opacity(0.1)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                
                Image(systemName: "person.badge.plus")
                    .font(.system(size: 32, weight: .medium))
                    .foregroundColor(.blue)
            }
            
            VStack(spacing: 8) {
                Text("创建账户")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text("加入Iter，开始你的旅行规划之旅")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.top, 20)
    }
}

struct FormView: View {
    @Binding var username: String
    @Binding var email: String
    @Binding var password: String
    @Binding var confirmPassword: String
    @Binding var showPassword: Bool
    @Binding var showConfirmPassword: Bool
    @Binding var agreedToTerms: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            UsernameField(username: $username)
            EmailField(email: $email)
            PasswordField(password: $password, showPassword: $showPassword)
            ConfirmPasswordField(
                password: password,
                confirmPassword: $confirmPassword,
                showConfirmPassword: $showConfirmPassword
            )
            TermsAgreement(agreedToTerms: $agreedToTerms)
        }
        .padding(.horizontal, 24)
    }
}

struct UsernameField: View {
    @Binding var username: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("用户名")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            HStack {
                Image(systemName: "person")
                    .foregroundColor(.secondary)
                    .frame(width: 20)
                
                TextField("请输入用户名", text: $username)
                    .textFieldStyle(PlainTextFieldStyle())
                    .disableAutocorrection(true)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
        }
    }
}

struct EmailField: View {
    @Binding var email: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("邮箱")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            HStack {
                Image(systemName: "envelope")
                    .foregroundColor(.secondary)
                    .frame(width: 20)
                
                TextField("请输入邮箱地址", text: $email)
                    .textFieldStyle(PlainTextFieldStyle())
                    .disableAutocorrection(true)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
        }
    }
}

struct PasswordField: View {
    @Binding var password: String
    @Binding var showPassword: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("密码")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            HStack {
                Image(systemName: "lock")
                    .foregroundColor(.secondary)
                    .frame(width: 20)
                
                if showPassword {
                    TextField("请输入密码（至少6位）", text: $password)
                        .textFieldStyle(PlainTextFieldStyle())
                } else {
                    SecureField("请输入密码（至少6位）", text: $password)
                        .textFieldStyle(PlainTextFieldStyle())
                }
                
                Button(action: { showPassword.toggle() }) {
                    Image(systemName: showPassword ? "eye.slash" : "eye")
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
        }
    }
}

struct ConfirmPasswordField: View {
    let password: String
    @Binding var confirmPassword: String
    @Binding var showConfirmPassword: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("确认密码")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            HStack {
                Image(systemName: "lock.fill")
                    .foregroundColor(.secondary)
                    .frame(width: 20)
                
                if showConfirmPassword {
                    TextField("请再次输入密码", text: $confirmPassword)
                        .textFieldStyle(PlainTextFieldStyle())
                } else {
                    SecureField("请再次输入密码", text: $confirmPassword)
                        .textFieldStyle(PlainTextFieldStyle())
                }
                
                Button(action: { showConfirmPassword.toggle() }) {
                    Image(systemName: showConfirmPassword ? "eye.slash" : "eye")
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
            
            if !confirmPassword.isEmpty && password != confirmPassword {
                Text("密码不匹配")
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
    }
}

struct TermsAgreement: View {
    @Binding var agreedToTerms: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: { agreedToTerms.toggle() }) {
                Image(systemName: agreedToTerms ? "checkmark.square.fill" : "square")
                    .foregroundColor(agreedToTerms ? .blue : .secondary)
                    .font(.system(size: 18))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("我已阅读并同意")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 4) {
                    Button("《用户协议》") {
                        // 处理用户协议点击
                    }
                    .font(.caption)
                    .foregroundColor(.blue)
                    
                    Text("和")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Button("《隐私政策》") {
                        // 处理隐私政策点击
                    }
                    .font(.caption)
                    .foregroundColor(.blue)
                }
            }
            
            Spacer()
        }
        .padding(.top, 8)
    }
}

struct ErrorView: View {
    let errorMessage: String?
    
    var body: some View {
        if let errorMessage = errorMessage {
            Text(errorMessage)
                .font(.subheadline)
                .foregroundColor(.red)
                .padding(.horizontal, 24)
                .multilineTextAlignment(.center)
        }
    }
}

struct ButtonsView: View {
    let isFormValid: Bool
    let isLoading: Bool
    let onRegister: () -> Void
    let onShowLogin: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Button(action: onRegister) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Text("创建账户")
                            .font(.headline)
                            .fontWeight(.semibold)
                    }
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: isFormValid ? [Color.blue, Color.blue.opacity(0.8)] : [Color.gray.opacity(0.3), Color.gray.opacity(0.2)]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(12)
            }
            .disabled(!isFormValid || isLoading)
            .padding(.horizontal, 24)
            
            HStack(spacing: 4) {
                Text("已有账户？")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Button("立即登录") {
                    onShowLogin()
                }
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.blue)
            }
        }
    }
}