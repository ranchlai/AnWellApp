//
//  AppViewModel.swift
//  AnWellApp
//
//  应用主视图模型
//

import Foundation
import SwiftUI
import Combine

class AppViewModel: ObservableObject {
    @Published var familyMembers: [FamilyMember] = []
    @Published var reminderTasks: [ReminderTask] = []
    @Published var currentUser: FamilyMember?
    @Published var activeReminder: ReminderTask?
    @Published var showEmergencyAlert: Bool = false
    @Published var isDarkMode: Bool = false
    @Published var familyGroups: [FamilyGroup] = []
    @Published var groupInvitations: [GroupInvitation] = []
    @Published var friendInvitations: [FriendInvitation] = []
    @Published var userProfile: UserProfile?
    
    init() {
        loadSampleData()
    }
    
    private func loadSampleData() {
        familyMembers = FamilyMember.sampleMembers
        reminderTasks = ReminderTask.sampleTasks
        currentUser = familyMembers.first
        familyGroups = FamilyGroup.sampleGroups
        
        // 创建用户资料
        if let user = currentUser {
            userProfile = UserProfile(
                id: user.id,
                name: user.name,
                role: user.role,
                avatar: user.avatar,
                phoneNumber: user.phoneNumber,
                shareCode: generateShareCode()
            )
        }
    }
    
    // 获取今日任务
    func getTodayTasks() -> [ReminderTask] {
        reminderTasks
            .filter { $0.isTodayTask() && !$0.isCompleted }
            .sorted { $0.time < $1.time }
    }
    
    // 获取周计划任务
    func getWeeklyTasks() -> [ReminderTask] {
        reminderTasks
            .filter { !$0.isTodayTask() }
            .sorted { $0.time < $1.time }
    }
    
    // 添加提醒
    func addReminder(_ task: ReminderTask) {
        reminderTasks.append(task)
        scheduleNotification(for: task)
    }
    
    // 删除提醒
    func deleteReminder(_ task: ReminderTask) {
        reminderTasks.removeAll { $0.id == task.id }
        cancelNotification(for: task)
    }
    
    // 完成任务
    func completeTask(_ task: ReminderTask) {
        if let index = reminderTasks.firstIndex(where: { $0.id == task.id }) {
            reminderTasks[index].isCompleted = true
        }
    }
    
    // 添加家庭成员
    func addFamilyMember(_ member: FamilyMember) {
        familyMembers.append(member)
    }
    
    // 获取家庭成员
    func getFamilyMember(by id: UUID) -> FamilyMember? {
        familyMembers.first { $0.id == id }
    }
    
    // 触发紧急警报
    func triggerEmergencyAlert() {
        showEmergencyAlert = true
    }
    
    // 取消紧急警报
    func cancelEmergencyAlert() {
        showEmergencyAlert = false
    }
    
    // 通知紧急联系人
    func notifyEmergencyContacts() {
        let emergencyContacts = familyMembers.filter { $0.isEmergencyContact }
        // TODO: 实际实现发送通知逻辑
        print("通知紧急联系人: \(emergencyContacts.map { $0.name })")
    }
    
    // 调度通知
    private func scheduleNotification(for task: ReminderTask) {
        NotificationManager.shared.scheduleReminder(for: task)
        print("已调度通知: \(task.title) at \(task.time)")
    }
    
    // 取消通知
    private func cancelNotification(for task: ReminderTask) {
        NotificationManager.shared.cancelReminder(for: task.id)
        print("已取消通知: \(task.title)")
    }
    
    // MARK: - Family Networking & Groups
    
    // 更新成员在线状态
    func updateMemberOnlineStatus(_ memberId: UUID, isOnline: Bool) {
        if let index = familyMembers.firstIndex(where: { $0.id == memberId }) {
            familyMembers[index].isOnline = isOnline
            familyMembers[index].lastSeen = Date()
        }
    }
    
    // 创建家庭群组
    func createFamilyGroup(name: String, description: String?, icon: String, createdBy: UUID) {
        let group = FamilyGroup(
            name: name,
            description: description,
            icon: icon,
            members: [createdBy],
            createdBy: createdBy
        )
        familyGroups.append(group)
        
        // 将创建者添加到群组
        if let index = familyMembers.firstIndex(where: { $0.id == createdBy }) {
            familyMembers[index].groups.append(group.id)
        }
    }
    
    // 邀请成员加入群组
    func inviteMemberToGroup(groupId: UUID, inviteeId: UUID, inviterId: UUID) {
        let invitation = GroupInvitation(
            groupId: groupId,
            inviterId: inviterId,
            inviteeId: inviteeId,
            expiresAt: Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
        )
        groupInvitations.append(invitation)
    }
    
    // 处理群组邀请
    func respondToGroupInvitation(_ invitationId: UUID, accepted: Bool) {
        if let index = groupInvitations.firstIndex(where: { $0.id == invitationId }) {
            let invitation = groupInvitations[index]
            
            if accepted {
                // 接受邀请
                groupInvitations[index].status = .accepted
                
                // 将成员添加到群组
                if let groupIndex = familyGroups.firstIndex(where: { $0.id == invitation.groupId }) {
                    familyGroups[groupIndex].members.append(invitation.inviteeId)
                }
                
                // 更新成员的群组列表
                if let memberIndex = familyMembers.firstIndex(where: { $0.id == invitation.inviteeId }) {
                    familyMembers[memberIndex].groups.append(invitation.groupId)
                }
            } else {
                // 拒绝邀请
                groupInvitations[index].status = .declined
            }
        }
    }
    
    // 获取群组成员
    func getGroupMembers(for groupId: UUID) -> [FamilyMember] {
        guard let group = familyGroups.first(where: { $0.id == groupId }) else {
            return []
        }
        return familyMembers.filter { group.members.contains($0.id) }
    }
    
    // 获取成员所属的群组
    func getMemberGroups(for memberId: UUID) -> [FamilyGroup] {
        guard let member = familyMembers.first(where: { $0.id == memberId }) else {
            return []
        }
        return familyGroups.filter { member.groups.contains($0.id) }
    }
    
    // 获取待处理的邀请
    func getPendingInvitations() -> [GroupInvitation] {
        return groupInvitations.filter { $0.status == .pending }
    }
    
    // 发送群组提醒
    func sendGroupReminder(groupId: UUID, title: String, content: String, time: Date, createdBy: UUID) {
        let groupMembers = getGroupMembers(for: groupId)
        
        for member in groupMembers {
            if member.id != createdBy { // 不给自己发送
                let task = ReminderTask(
                    targetMember: member.id,
                    title: title,
                    content: content,
                    icon: "📢",
                    time: time,
                    recurrence: .once,
                    notificationMethod: ReminderTask.NotificationMethod(),
                    createdBy: createdBy
                )
                addReminder(task)
            }
        }
    }
    
    // MARK: - 朋友邀请功能
    
    // 生成分享码
    private func generateShareCode() -> String {
        let characters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<8).map { _ in characters.randomElement()! })
    }
    
    // 创建朋友邀请
    func createFriendInvitation(type: FriendInvitation.InvitationType, inviteeInfo: String) -> FriendInvitation {
        var invitation = FriendInvitation(
            inviterId: currentUser?.id ?? UUID(),
            invitationType: type,
            expiresAt: Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
        )
        
        switch type {
        case .nfc:
            invitation.nfcData = inviteeInfo
        case .qrCode:
            invitation.qrCodeData = inviteeInfo
        case .phoneNumber:
            invitation.inviteePhoneNumber = inviteeInfo
        case .email:
            invitation.inviteeEmail = inviteeInfo
        }
        
        friendInvitations.append(invitation)
        return invitation
    }
    
    // 接受朋友邀请
    func acceptFriendInvitation(_ invitation: FriendInvitation) {
        guard let inviter = familyMembers.first(where: { $0.id == invitation.inviterId }) else { return }
        
        // 创建新的家庭成员
        let newMember = FamilyMember(
            name: inviter.name,
            role: .friend,
            avatar: inviter.avatar,
            phoneNumber: invitation.inviteePhoneNumber,
            isEmergencyContact: false
        )
        
        familyMembers.append(newMember)
        
        // 更新邀请状态
        if let index = friendInvitations.firstIndex(where: { $0.id == invitation.id }) {
            friendInvitations[index].status = .accepted
        }
    }
    
    // 拒绝朋友邀请
    func declineFriendInvitation(_ invitation: FriendInvitation) {
        if let index = friendInvitations.firstIndex(where: { $0.id == invitation.id }) {
            friendInvitations[index].status = .declined
        }
    }
    
    // 获取待处理的朋友邀请
    func getPendingFriendInvitations() -> [FriendInvitation] {
        friendInvitations.filter { $0.status == .pending }
    }
    
    // 通过分享码添加朋友
    func addFriendByShareCode(_ shareCode: String) -> Bool {
        // 这里应该通过网络请求验证分享码
        // 模拟添加成功
        let newMember = FamilyMember(
            name: "新朋友",
            role: .friend,
            avatar: "👤",
            phoneNumber: nil,
            isEmergencyContact: false
        )
        familyMembers.append(newMember)
        return true
    }
    
    // 生成二维码数据
    func generateQRCodeData() -> String? {
        guard let profile = userProfile else { return nil }
        
        let qrData = [
            "type": "friend_invitation",
            "userId": profile.id.uuidString,
            "name": profile.name,
            "shareCode": profile.shareCode,
            "timestamp": String(Int(Date().timeIntervalSince1970))
        ]
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: qrData)
            return String(data: jsonData, encoding: .utf8)
        } catch {
            return nil
        }
    }
    
    // 解析二维码数据
    func parseQRCodeData(_ data: String) -> (isValid: Bool, userInfo: [String: Any]?) {
        guard let jsonData = data.data(using: .utf8) else {
            return (false, nil)
        }
        
        do {
            let json = try JSONSerialization.jsonObject(with: jsonData) as? [String: Any]
            if let type = json?["type"] as? String, type == "friend_invitation" {
                return (true, json)
            }
            return (false, nil)
        } catch {
            return (false, nil)
        }
    }
}

