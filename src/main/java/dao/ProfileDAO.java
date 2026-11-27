package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import dto.ProfileDTO;
import util.DBUtil;

public class ProfileDAO {

    public ProfileDTO findByUserId(int userId) throws SQLException {
        String sql = "SELECT username, nickname, created_at FROM users WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    ProfileDTO p = new ProfileDTO();
                    p.setUsername(rs.getString("username"));
                    p.setNickname(rs.getString("nickname"));
                    p.setCreatedAt(rs.getTimestamp("created_at"));
                    return p;
                }
            }
        }
        return null;
    }

    public boolean updateNickname(int userId, String nickname) throws SQLException {
        String sql = "UPDATE users SET nickname = ? WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nickname);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        }
    }
}
