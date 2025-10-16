//
//  FamilyMember.swift
//  AnWellApp
//
//  家庭成员数据模型
//

import Foundation
import SwiftUI

struct FamilyMember: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var role: MemberRole
    var avatar: String // 头像图标名称
    var phoneNumber: String?
    var isEmergencyContact: Bool
    var location: LocationInfo?
    var isOnline: Bool = false
    var lastSeen: Date = Date()
    var deviceInfo: DeviceInfo?
    var groups: [UUID] = [] // 所属群组ID列表
    var permissions: MemberPermissions = MemberPermissions()
    
    enum MemberRole: String, Codable, CaseIterable {
        case grandpa = "爷爷"
        case grandma = "奶奶"
        case father = "爸爸"
        case mother = "妈妈"
        case son = "儿子"
        case daughter = "女儿"
        case friend = "朋友"
        case other = "其他"
        
        var icon: String {
            switch self {
            case .grandpa: return "👴"
            case .grandma: return "👵"
            case .father: return "👨"
            case .mother: return "👩"
            case .son: return "👦"
            case .daughter: return "👧"
            case .friend: return "👤"
            case .other: return "👤"
            }
        }
    }
}

struct LocationInfo: Codable, Hashable {
    var latitude: Double
    var longitude: Double
    var address: String?
    var status: LocationStatus
    var lastUpdated: Date
    
    enum LocationStatus: String, Codable {
        case home = "在家"
        case school = "在学校"
        case outside = "在外出"
        case unknown = "未知"
    }
}

struct DeviceInfo: Codable, Hashable {
    var deviceType: DeviceType
    var deviceName: String
    var batteryLevel: Int?
    var isCharging: Bool = false
    var appVersion: String
    
    enum DeviceType: String, Codable {
        case iPhone = "iPhone"
        case iPad = "iPad"
        case android = "Android"
        case watch = "Apple Watch"
        case other = "其他"
    }
}

struct MemberPermissions: Codable, Hashable {
    var canCreateReminders: Bool = true
    var canEditReminders: Bool = true
    var canViewLocation: Bool = true
    var canManageGroups: Bool = false
    var canInviteMembers: Bool = false
    var canDeleteReminders: Bool = false
}

// 家庭群组模型
struct FamilyGroup: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var description: String?
    var icon: String
    var members: [UUID] = [] // 成员ID列表
    var createdBy: UUID
    var createdAt: Date = Date()
    var isActive: Bool = true
    var settings: GroupSettings = GroupSettings()
    
    struct GroupSettings: Codable {
        var allowMemberInvite: Bool = true
        var requireApproval: Bool = false
        var maxMembers: Int = 20
        var isPrivate: Bool = false
    }
}

// 群组邀请模型
struct GroupInvitation: Identifiable, Codable {
    var id: UUID = UUID()
    var groupId: UUID
    var inviterId: UUID
    var inviteeId: UUID
    var status: InvitationStatus = .pending
    var createdAt: Date = Date()
    var expiresAt: Date
    
    enum InvitationStatus: String, Codable {
        case pending = "待处理"
        case accepted = "已接受"
        case declined = "已拒绝"
        case expired = "已过期"
    }
}

// 朋友邀请模型
struct FriendInvitation: Identifiable, Codable {
    var id: UUID = UUID()
    var inviterId: UUID
    var inviteeId: UUID?
    var inviteePhoneNumber: String?
    var inviteeEmail: String?
    var status: InvitationStatus = .pending
    var invitationType: InvitationType
    var createdAt: Date = Date()
    var expiresAt: Date
    var nfcData: String? // NFC数据
    var qrCodeData: String? // 二维码数据
    
    enum InvitationType: String, Codable {
        case nfc = "NFC碰一碰"
        case qrCode = "扫码添加"
        case phoneNumber = "手机号"
        case email = "邮箱"
    }
    
    enum InvitationStatus: String, Codable {
        case pending = "待处理"
        case accepted = "已接受"
        case declined = "已拒绝"
        case expired = "已过期"
    }
}

// 用户资料模型（用于分享）
struct UserProfile: Codable {
    var id: UUID
    var name: String
    var role: FamilyMember.MemberRole
    var avatar: String
    var phoneNumber: String?
    var email: String?
    var shareCode: String // 分享码
    var createdAt: Date = Date()
}

// 示例数据
extension FamilyMember {
    static let sampleMembers: [FamilyMember] = [
        FamilyMember(
            name: "奶奶",
            role: .grandma,
            avatar: "👵",
            phoneNumber: "138****1234",
            isEmergencyContact: false,
            location: LocationInfo(
                latitude: 39.9042,
                longitude: 116.4074,
                address: "北京市东城区",
                status: .home,
                lastUpdated: Date()
            )
        ),
        FamilyMember(
            name: "儿子",
            role: .son,
            avatar: "👦",
            phoneNumber: "139****5678",
            isEmergencyContact: false,
            location: LocationInfo(
                latitude: 39.9142,
                longitude: 116.4174,
                address: "某小学",
                status: .school,
                lastUpdated: Date()
            )
        ),
        FamilyMember(
            name: "女儿",
            role: .daughter,
            avatar: "👧",
            phoneNumber: "136****9012",
            isEmergencyContact: true,
            location: LocationInfo(
                latitude: 39.8942,
                longitude: 116.3974,
                address: "某公司",
                status: .outside,
                lastUpdated: Date()
            )
        )
    ]
}

// 示例群组数据
extension FamilyGroup {
    static let sampleGroups: [FamilyGroup] = [
        FamilyGroup(
            name: "核心家庭",
            description: "主要家庭成员群组",
            icon: "👨‍👩‍👧‍👦",
            members: [], // 将在AppViewModel中动态设置
            createdBy: FamilyMember.sampleMembers[0].id
        ),
        FamilyGroup(
            name: "长辈关怀",
            description: "专门关心爷爷奶奶的群组",
            icon: "👴👵",
            members: [],
            createdBy: FamilyMember.sampleMembers[1].id
        ),
        FamilyGroup(
            name: "孩子学习",
            description: "关注孩子学习和成长的群组",
            icon: "📚",
            members: [],
            createdBy: FamilyMember.sampleMembers[2].id
        )
    ]
}

