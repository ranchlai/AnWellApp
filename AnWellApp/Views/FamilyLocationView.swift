//
//  FamilyLocationView.swift
//  AnWellApp
//
//  家人位置共享页面
//

import SwiftUI
import MapKit

struct FamilyLocationView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 39.9042, longitude: 116.4074),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    @State private var selectedMember: FamilyMember?
    
    var body: some View {
        ZStack {
            AppTheme.Colors.background(isDark: viewModel.isDarkMode)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 家庭成员状态列表
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppTheme.Spacing.medium) {
                        ForEach(viewModel.familyMembers) { member in
                            FamilyMemberStatusCard(
                                member: member,
                                isSelected: selectedMember?.id == member.id,
                                action: {
                                    selectMember(member)
                                }
                            )
                        }
                    }
                    .padding(AppTheme.Spacing.medium)
                }
                .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
                
                // 地图视图
                Map(coordinateRegion: $region, annotationItems: viewModel.familyMembers.filter { $0.location != nil }) { member in
                    MapAnnotation(coordinate: CLLocationCoordinate2D(
                        latitude: member.location!.latitude,
                        longitude: member.location!.longitude
                    )) {
                        VStack {
                            Text(member.role.icon)
                                .font(.system(size: 40))
                                .shadow(color: .black.opacity(0.3), radius: 3, x: 0, y: 2)
                            
                            Text(member.name)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(AppTheme.Colors.accentColor)
                                .cornerRadius(8)
                        }
                    }
                }
                .ignoresSafeArea(edges: .bottom)
                
                // 选中成员详情
                if let member = selectedMember, let location = member.location {
                    memberDetailCard(member: member, location: location)
                }
            }
        }
        .navigationTitle("家人位置")
        .navigationBarTitleDisplayMode(.large)
    }
    
    private func selectMember(_ member: FamilyMember) {
        selectedMember = member
        if let location = member.location {
            withAnimation {
                region.center = CLLocationCoordinate2D(
                    latitude: location.latitude,
                    longitude: location.longitude
                )
            }
        }
    }
    
    private func memberDetailCard(member: FamilyMember, location: LocationInfo) -> some View {
        VStack(spacing: AppTheme.Spacing.small) {
            HStack {
                Text(member.role.icon)
                    .font(.system(size: 48))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(member.name)
                        .font(AppTheme.Fonts.headline)
                        .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                    
                    HStack {
                        Circle()
                            .fill(statusColor(location.status))
                            .frame(width: 12, height: 12)
                        
                        Text(location.status.rawValue)
                            .font(AppTheme.Fonts.body)
                            .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.8))
                    }
                }
                
                Spacer()
                
                Button(action: {
                    selectedMember = nil
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.3))
                }
            }
            
            if let address = location.address {
                HStack {
                    Image(systemName: "location.fill")
                        .font(.system(size: 20))
                        .foregroundColor(AppTheme.Colors.accentColor)
                    
                    Text(address)
                        .font(AppTheme.Fonts.body)
                        .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                    
                    Spacer()
                }
            }
            
            Text("更新于 \(formatTime(location.lastUpdated))")
                .font(AppTheme.Fonts.caption)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.5))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(AppTheme.Spacing.medium)
        .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
        .cornerRadius(AppTheme.CornerRadius.medium)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: -2)
        .padding(AppTheme.Spacing.medium)
    }
    
    private func statusColor(_ status: LocationInfo.LocationStatus) -> Color {
        switch status {
        case .home:
            return .green
        case .school:
            return .blue
        case .outside:
            return .orange
        case .unknown:
            return .gray
        }
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}

// 家庭成员状态卡片
struct FamilyMemberStatusCard: View {
    let member: FamilyMember
    let isSelected: Bool
    let action: () -> Void
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: AppTheme.Spacing.tiny) {
                // 头像
                ZStack(alignment: .bottomTrailing) {
                    Text(member.role.icon)
                        .font(.system(size: 56))
                        .frame(width: 80, height: 80)
                        .background(isSelected ? AppTheme.Colors.accentColor.opacity(0.2) : Color.clear)
                        .cornerRadius(40)
                    
                    // 状态指示器
                    if let location = member.location {
                        Circle()
                            .fill(statusColor(location.status))
                            .frame(width: 16, height: 16)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: 2)
                            )
                    }
                }
                
                // 名字
                Text(member.name)
                    .font(AppTheme.Fonts.body)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                
                // 状态
                if let location = member.location {
                    Text(location.status.rawValue)
                        .font(AppTheme.Fonts.caption)
                        .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                }
            }
            .frame(width: 120)
            .padding(AppTheme.Spacing.small)
            .background(isSelected ? AppTheme.Colors.accentColor.opacity(0.1) : Color.clear)
            .cornerRadius(AppTheme.CornerRadius.medium)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                    .stroke(isSelected ? AppTheme.Colors.accentColor : Color.clear, lineWidth: 2)
            )
        }
    }
    
    private func statusColor(_ status: LocationInfo.LocationStatus) -> Color {
        switch status {
        case .home:
            return .green
        case .school:
            return .blue
        case .outside:
            return .orange
        case .unknown:
            return .gray
        }
    }
}

#Preview {
    NavigationView {
        FamilyLocationView()
            .environmentObject(AppViewModel())
    }
}

