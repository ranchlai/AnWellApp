//
//  FamilyMembersView.swift
//  AnWellApp
//
//  家庭成员管理页面
//

import SwiftUI

struct FamilyMembersView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var showAddMember = false
    @State private var showAddFriend = false
    @State private var showMyQRCode = false
    
    var body: some View {
        ZStack {
            AppTheme.Colors.background(isDark: viewModel.isDarkMode)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: AppTheme.Spacing.medium) {
                    ForEach(viewModel.familyMembers) { member in
                        FamilyMemberCard(member: member)
                    }
                }
                .padding(AppTheme.Spacing.medium)
            }
        }
        .navigationTitle("家庭成员")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: {
                        showAddMember = true
                    }) {
                        Label("添加家庭成员", systemImage: "person.badge.plus")
                    }
                    
                    Button(action: {
                        showAddFriend = true
                    }) {
                        Label("添加朋友", systemImage: "person.2.badge.plus")
                    }
                    
                    Button(action: {
                        showMyQRCode = true
                    }) {
                        Label("我的二维码", systemImage: "qrcode")
                    }
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(AppTheme.Colors.accentColor)
                }
            }
        }
        .sheet(isPresented: $showAddMember) {
            AddFamilyMemberView()
        }
        .sheet(isPresented: $showAddFriend) {
            AddFriendView()
        }
        .sheet(isPresented: $showMyQRCode) {
            MyQRCodeView()
        }
    }
}

// 家庭成员卡片
struct FamilyMemberCard: View {
    let member: FamilyMember
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.medium) {
            // 头像
            ZStack {
                Text(member.role.icon)
                    .font(.system(size: 64))
                
                // 在线状态指示器
                if member.isOnline {
                    Circle()
                        .fill(AppTheme.Colors.safeGreen)
                        .frame(width: 16, height: 16)
                        .offset(x: 20, y: -20)
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                // 名字和角色
                HStack {
                    Text(member.name)
                        .font(AppTheme.Fonts.title2)
                        .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                    
                    Text(member.role.rawValue)
                        .font(AppTheme.Fonts.body)
                        .foregroundColor(AppTheme.Colors.accentColor)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(AppTheme.Colors.accentColor.opacity(0.2))
                        .cornerRadius(8)
                }
                
                // 电话号码
                if let phone = member.phoneNumber {
                    HStack {
                        Image(systemName: "phone.fill")
                            .font(.system(size: 18))
                        Text(phone)
                            .font(AppTheme.Fonts.body)
                    }
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                }
                
                // 状态信息
                HStack(spacing: AppTheme.Spacing.medium) {
                    if member.isEmergencyContact {
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.yellow)
                            Text("紧急联系人")
                                .font(AppTheme.Fonts.caption)
                                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                        }
                    }
                    
                    if !member.groups.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "person.2.fill")
                                .font(.system(size: 12))
                                .foregroundColor(AppTheme.Colors.accentColor)
                            Text("\(member.groups.count)个群组")
                                .font(AppTheme.Fonts.caption)
                                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                        }
                    }
                }
            }
            
            Spacer()
            
            // 操作按钮
            if let phone = member.phoneNumber {
                Button(action: {
                    callMember(phone: phone)
                }) {
                    Image(systemName: "phone.circle.fill")
                        .font(.system(size: 48))
                        .foregroundColor(AppTheme.Colors.safeGreen)
                }
            }
        }
        .padding(AppTheme.Spacing.medium)
        .taskCardStyle(isDark: viewModel.isDarkMode)
    }
    
    private func callMember(phone: String) {
        let cleanPhone = phone.replacingOccurrences(of: "*", with: "")
        if let url = URL(string: "tel://\(cleanPhone)") {
            UIApplication.shared.open(url)
        }
    }
}

// 添加家庭成员视图
struct AddFamilyMemberView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var name = ""
    @State private var selectedRole: FamilyMember.MemberRole = .other
    @State private var phoneNumber = ""
    @State private var isEmergencyContact = false
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.Colors.background(isDark: viewModel.isDarkMode)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.large) {
                        // 角色选择
                        VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
                            Text("关系")
                                .font(AppTheme.Fonts.headline)
                                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                            
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: AppTheme.Spacing.small) {
                                ForEach(FamilyMember.MemberRole.allCases, id: \.self) { role in
                                    Button(action: {
                                        selectedRole = role
                                    }) {
                                        VStack(spacing: 8) {
                                            Text(role.icon)
                                                .font(.system(size: 40))
                                            Text(role.rawValue)
                                                .font(AppTheme.Fonts.body)
                                                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                                        }
                                        .frame(height: 100)
                                        .frame(maxWidth: .infinity)
                                        .background(selectedRole == role ? AppTheme.Colors.accentColor.opacity(0.3) : AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
                                        .cornerRadius(AppTheme.CornerRadius.small)
                                    }
                                }
                            }
                        }
                        
                        // 名字输入
                        VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
                            Text("名字")
                                .font(AppTheme.Fonts.headline)
                                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                            
                            TextField("请输入名字", text: $name)
                                .font(AppTheme.Fonts.body)
                                .padding(AppTheme.Spacing.medium)
                                .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
                                .cornerRadius(AppTheme.CornerRadius.small)
                        }
                        
                        // 电话号码
                        VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
                            Text("电话号码（可选）")
                                .font(AppTheme.Fonts.headline)
                                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                            
                            TextField("请输入电话号码", text: $phoneNumber)
                                .font(AppTheme.Fonts.body)
                                .keyboardType(.phonePad)
                                .padding(AppTheme.Spacing.medium)
                                .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
                                .cornerRadius(AppTheme.CornerRadius.small)
                        }
                        
                        // 紧急联系人
                        Toggle("设为紧急联系人", isOn: $isEmergencyContact)
                            .font(AppTheme.Fonts.body)
                            .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                        
                        // 保存按钮
                        Button(action: saveMember) {
                            Text("保存")
                        }
                        .buttonStyle(LargeButtonStyle(
                            backgroundColor: AppTheme.Colors.accentColor,
                            foregroundColor: .white,
                            fontSize: 32
                        ))
                        .disabled(name.isEmpty)
                        .opacity(name.isEmpty ? 0.5 : 1.0)
                    }
                    .padding(AppTheme.Spacing.medium)
                }
            }
            .navigationTitle("添加家人")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                    .font(AppTheme.Fonts.body)
                }
            }
        }
    }
    
    private func saveMember() {
        let member = FamilyMember(
            name: name,
            role: selectedRole,
            avatar: selectedRole.icon,
            phoneNumber: phoneNumber.isEmpty ? nil : phoneNumber,
            isEmergencyContact: isEmergencyContact
        )
        
        viewModel.addFamilyMember(member)
        dismiss()
    }
}

#Preview {
    NavigationView {
        FamilyMembersView()
            .environmentObject(AppViewModel())
    }
}

