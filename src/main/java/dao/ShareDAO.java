package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

import dto.CapsuleDTO;
import dto.PersonDTO;
import util.DBUtil;

public class ShareDAO {

    public Integer findUserIdByUsername(String username) throws SQLException {
        String sql = "SELECT id FROM users WHERE username = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return null;
    }

    public String findNickname(int userId) throws SQLException {
        String sql = "SELECT nickname FROM users WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getString(1);
                }
            }
        }
        return "";
    }

    public String roleOf(CapsuleDTO capsule, int userId) throws SQLException {
        if (capsule.getOwnerId() == userId) {
            return "owner";
        }
        if (capsule.isDiary()) {
            return "none";
        }
        if (isMember(capsule.getId(), userId)) {
            return "member";
        }
        if (capsule.getShareToken() != null && isRecipient(capsule.getId(), userId)) {
            return "recipient";
        }
        return "none";
    }

    public boolean isMember(int capsuleId, int userId) throws SQLException {
        return exists("SELECT 1 FROM capsule_members WHERE capsule_id = ? AND user_id = ?", capsuleId, userId);
    }

    public boolean isRecipient(int capsuleId, int userId) throws SQLException {
        return exists("SELECT 1 FROM capsule_recipients WHERE capsule_id = ? AND user_id = ?", capsuleId, userId);
    }

    public boolean addRecipient(int capsuleId, int userId) throws SQLException {
        return change("INSERT IGNORE INTO capsule_recipients (capsule_id, user_id) VALUES (?, ?)", capsuleId, userId);
    }

    public boolean removeRecipient(int capsuleId, int userId) throws SQLException {
        return change("DELETE FROM capsule_recipients WHERE capsule_id = ? AND user_id = ?", capsuleId, userId);
    }

    public boolean addMember(int capsuleId, int userId) throws SQLException {
        return change("INSERT IGNORE INTO capsule_members (capsule_id, user_id) VALUES (?, ?)", capsuleId, userId);
    }

    public boolean removeMember(int capsuleId, int userId) throws SQLException {
        return change("DELETE FROM capsule_members WHERE capsule_id = ? AND user_id = ?", capsuleId, userId);
    }

    public List<PersonDTO> findRecipients(int capsuleId) throws SQLException {
        String sql = "SELECT u.id, u.username, u.nickname, NULL AS note, NULL AS noted_at "
                + "FROM capsule_recipients r JOIN users u ON u.id = r.user_id "
                + "WHERE r.capsule_id = ? ORDER BY u.username";
        return queryPeople(sql, capsuleId);
    }

    public List<PersonDTO> findMembers(int capsuleId) throws SQLException {
        String sql = "SELECT u.id, u.username, u.nickname, m.note AS note, m.noted_at AS noted_at "
                + "FROM capsule_members m JOIN users u ON u.id = m.user_id "
                + "WHERE m.capsule_id = ? ORDER BY u.username";
        return queryPeople(sql, capsuleId);
    }

    public PersonDTO findMember(int capsuleId, int userId) throws SQLException {
        for (PersonDTO p : findMembers(capsuleId)) {
            if (p.getUserId() == userId) {
                return p;
            }
        }
        return null;
    }

    public boolean saveNote(int capsuleId, int userId, String note) throws SQLException {
        String sql = "UPDATE capsule_members SET note = ?, noted_at = ? WHERE capsule_id = ? AND user_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (note == null || note.isEmpty()) {
                ps.setNull(1, java.sql.Types.LONGVARCHAR);
                ps.setNull(2, java.sql.Types.TIMESTAMP);
            } else {
                ps.setString(1, note);
                ps.setTimestamp(2, new Timestamp(System.currentTimeMillis()));
            }
            ps.setInt(3, capsuleId);
            ps.setInt(4, userId);
            return ps.executeUpdate() > 0;
        }
    }

    private boolean exists(String sql, int capsuleId, int userId) throws SQLException {
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, capsuleId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    private boolean change(String sql, int capsuleId, int userId) throws SQLException {
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, capsuleId);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        }
    }

    private List<PersonDTO> queryPeople(String sql, int capsuleId) throws SQLException {
        List<PersonDTO> list = new ArrayList<PersonDTO>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, capsuleId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    PersonDTO p = new PersonDTO();
                    p.setUserId(rs.getInt("id"));
                    p.setUsername(rs.getString("username"));
                    p.setNickname(rs.getString("nickname"));
                    p.setNote(rs.getString("note"));
                    p.setNotedAt(rs.getTimestamp("noted_at"));
                    list.add(p);
                }
            }
        }
        return list;
    }
}
