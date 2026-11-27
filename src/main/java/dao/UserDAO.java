package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import dto.UserDTO;
import util.DBUtil;
import util.PasswordUtil;

public class UserDAO {

    /** 회원 등록. 비밀번호는 평문으로 받아 SHA-256으로 저장. 성공 시 true */
    public boolean insert(UserDTO user) {
        String sql = "INSERT INTO users (username, password, nickname, lang) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, user.getUsername());
            ps.setString(2, PasswordUtil.sha256(user.getPassword()));
            ps.setString(3, user.getNickname());
            ps.setString(4, user.getLang() == null ? "ko" : user.getLang());
            return ps.executeUpdate() == 1;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean existsByUsername(String username) {
        String sql = "SELECT 1 FROM users WHERE username = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** 로그인. 평문 비밀번호를 받아 해시 비교, 성공 시 UserDTO(비밀번호 제외), 실패 시 null */
    public UserDTO login(String username, String password) {
        String sql = "SELECT id, username, nickname, lang, created_at FROM users WHERE username = ? AND password = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setString(2, PasswordUtil.sha256(password));
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    UserDTO u = new UserDTO();
                    u.setId(rs.getInt("id"));
                    u.setUsername(rs.getString("username"));
                    u.setNickname(rs.getString("nickname"));
                    u.setLang(rs.getString("lang"));
                    u.setCreatedAt(rs.getTimestamp("created_at"));
                    return u;
                }
                return null;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }
    }
}
