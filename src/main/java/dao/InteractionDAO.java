package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import dto.CommentDTO;
import util.DBUtil;

public class InteractionDAO {

    public void addComment(int capsuleId, int userId, String content) throws SQLException {
        String sql = "INSERT INTO comments (capsule_id, user_id, content) VALUES (?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, capsuleId);
            ps.setInt(2, userId);
            ps.setString(3, content);
            ps.executeUpdate();
        }
    }

    public List<CommentDTO> findComments(int capsuleId) throws SQLException {
        String sql = "SELECT c.id, c.capsule_id, c.user_id, u.nickname, c.content, c.created_at "
                + "FROM comments c JOIN users u ON u.id = c.user_id "
                + "WHERE c.capsule_id = ? ORDER BY c.created_at ASC, c.id ASC";
        List<CommentDTO> list = new ArrayList<CommentDTO>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, capsuleId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    CommentDTO c = new CommentDTO();
                    c.setId(rs.getInt("id"));
                    c.setCapsuleId(rs.getInt("capsule_id"));
                    c.setUserId(rs.getInt("user_id"));
                    c.setNickname(rs.getString("nickname"));
                    c.setContent(rs.getString("content"));
                    c.setCreatedAt(rs.getTimestamp("created_at"));
                    list.add(c);
                }
            }
        }
        return list;
    }

    public boolean deleteComment(int commentId, int capsuleId, int requesterId, boolean capsuleOwner)
            throws SQLException {
        String sql = capsuleOwner
                ? "DELETE FROM comments WHERE id = ? AND capsule_id = ?"
                : "DELETE FROM comments WHERE id = ? AND capsule_id = ? AND user_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, commentId);
            ps.setInt(2, capsuleId);
            if (!capsuleOwner) {
                ps.setInt(3, requesterId);
            }
            return ps.executeUpdate() > 0;
        }
    }

    public String findMyReaction(int capsuleId, int userId) throws SQLException {
        String sql = "SELECT reaction FROM capsule_reactions WHERE capsule_id = ? AND user_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, capsuleId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getString(1);
                }
            }
        }
        return null;
    }

    public void setReaction(int capsuleId, int userId, String reaction) throws SQLException {
        String updateSql = "UPDATE capsule_reactions SET reaction = ?, created_at = CURRENT_TIMESTAMP "
                + "WHERE capsule_id = ? AND user_id = ?";
        String insertSql = "INSERT INTO capsule_reactions (capsule_id, user_id, reaction) VALUES (?, ?, ?)";
        try (Connection conn = DBUtil.getConnection()) {
            int updated;
            try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
                ps.setString(1, reaction);
                ps.setInt(2, capsuleId);
                ps.setInt(3, userId);
                updated = ps.executeUpdate();
            }
            if (updated == 0) {
                try (PreparedStatement ps = conn.prepareStatement(insertSql)) {
                    ps.setInt(1, capsuleId);
                    ps.setInt(2, userId);
                    ps.setString(3, reaction);
                    ps.executeUpdate();
                }
            }
        }
    }

    public void clearReaction(int capsuleId, int userId) throws SQLException {
        String sql = "DELETE FROM capsule_reactions WHERE capsule_id = ? AND user_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, capsuleId);
            ps.setInt(2, userId);
            ps.executeUpdate();
        }
    }

    public Map<String, Integer> countReactions(int capsuleId) throws SQLException {
        String sql = "SELECT reaction, COUNT(*) AS cnt FROM capsule_reactions WHERE capsule_id = ? GROUP BY reaction";
        Map<String, Integer> counts = new LinkedHashMap<String, Integer>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, capsuleId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    counts.put(rs.getString("reaction"), rs.getInt("cnt"));
                }
            }
        }
        return counts;
    }
}
