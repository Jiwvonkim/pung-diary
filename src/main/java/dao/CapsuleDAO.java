package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

import dto.CapsuleDTO;
import dto.CapsuleFileDTO;
import util.DBUtil;

public class CapsuleDAO {

    private static final String CAPSULE_COLUMNS =
            "id, owner_id, kind, title, content, open_at, opened_at, created_at, share_token";

    private static final String JOIN_SELECT =
            "SELECT k.id, k.owner_id, k.kind, k.title, k.content, k.open_at, k.opened_at, k.created_at, "
            + "k.share_token, u.nickname AS owner_nickname";

    public int insert(CapsuleDTO capsule, List<CapsuleFileDTO> files) throws SQLException {
        String capsuleSql = "INSERT INTO capsules (owner_id, kind, title, content, open_at) VALUES (?, ?, ?, ?, ?)";

        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            int capsuleId;
            try (PreparedStatement ps = conn.prepareStatement(capsuleSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, capsule.getOwnerId());
                ps.setString(2, capsule.getKind());
                ps.setString(3, capsule.getTitle());
                ps.setString(4, capsule.getContent());
                ps.setTimestamp(5, capsule.getOpenAt());
                ps.executeUpdate();
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (!rs.next()) {
                        throw new SQLException("capsule id was not generated");
                    }
                    capsuleId = rs.getInt(1);
                }
            }

            insertFiles(conn, capsuleId, files);

            conn.commit();
            return capsuleId;
        } catch (SQLException e) {
            rollbackQuietly(conn);
            throw e;
        } finally {
            closeQuietly(conn);
        }
    }

    public boolean update(CapsuleDTO capsule, List<Integer> removeFileIds, List<CapsuleFileDTO> newFiles)
            throws SQLException {
        String diarySql = "UPDATE capsules SET title = ?, content = ? "
                + "WHERE id = ? AND owner_id = ? AND kind = 'diary'";
        String capsuleSql = "UPDATE capsules SET title = ?, content = ?, open_at = ? "
                + "WHERE id = ? AND owner_id = ? AND kind = 'capsule' AND opened_at IS NULL AND open_at > ?";
        String removeSql = "DELETE FROM capsule_files WHERE id = ? AND capsule_id = ?";

        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            int updated;
            if (capsule.isDiary()) {
                try (PreparedStatement ps = conn.prepareStatement(diarySql)) {
                    ps.setString(1, capsule.getTitle());
                    ps.setString(2, capsule.getContent());
                    ps.setInt(3, capsule.getId());
                    ps.setInt(4, capsule.getOwnerId());
                    updated = ps.executeUpdate();
                }
            } else {
                try (PreparedStatement ps = conn.prepareStatement(capsuleSql)) {
                    ps.setString(1, capsule.getTitle());
                    ps.setString(2, capsule.getContent());
                    ps.setTimestamp(3, capsule.getOpenAt());
                    ps.setInt(4, capsule.getId());
                    ps.setInt(5, capsule.getOwnerId());
                    ps.setTimestamp(6, new Timestamp(System.currentTimeMillis()));
                    updated = ps.executeUpdate();
                }
            }

            if (updated == 0) {
                conn.rollback();
                return false;
            }

            if (removeFileIds != null && !removeFileIds.isEmpty()) {
                try (PreparedStatement ps = conn.prepareStatement(removeSql)) {
                    for (Integer fileId : removeFileIds) {
                        ps.setInt(1, fileId);
                        ps.setInt(2, capsule.getId());
                        ps.addBatch();
                    }
                    ps.executeBatch();
                }
            }

            insertFiles(conn, capsule.getId(), newFiles);

            conn.commit();
            return true;
        } catch (SQLException e) {
            rollbackQuietly(conn);
            throw e;
        } finally {
            closeQuietly(conn);
        }
    }

    public boolean delete(int id, int ownerId) throws SQLException {
        String sql = "DELETE FROM capsules WHERE id = ? AND owner_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.setInt(2, ownerId);
            return ps.executeUpdate() > 0;
        }
    }

    public List<CapsuleDTO> findByOwner(int ownerId) throws SQLException {
        String sql = "SELECT " + CAPSULE_COLUMNS
                + " FROM capsules WHERE owner_id = ? ORDER BY created_at DESC, id DESC";
        List<CapsuleDTO> list = new ArrayList<CapsuleDTO>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, ownerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapCapsule(rs));
                }
            }
        }
        return list;
    }

    public CapsuleDTO findById(int id) throws SQLException {
        String sql = "SELECT " + CAPSULE_COLUMNS + " FROM capsules WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapCapsule(rs);
                }
            }
        }
        return null;
    }

    public List<CapsuleFileDTO> findFiles(int capsuleId) throws SQLException {
        String sql = "SELECT id, capsule_id, original_name, saved_name, file_size "
                + "FROM capsule_files WHERE capsule_id = ? ORDER BY id";
        List<CapsuleFileDTO> list = new ArrayList<CapsuleFileDTO>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, capsuleId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapFile(rs));
                }
            }
        }
        return list;
    }

    public CapsuleFileDTO findFileById(int fileId) throws SQLException {
        String sql = "SELECT id, capsule_id, original_name, saved_name, file_size "
                + "FROM capsule_files WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, fileId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapFile(rs);
                }
            }
        }
        return null;
    }

    public boolean markOpened(int id, int ownerId) throws SQLException {
        String sql = "UPDATE capsules SET opened_at = ? "
                + "WHERE id = ? AND owner_id = ? AND kind = 'capsule' AND opened_at IS NULL AND open_at <= ?";
        Timestamp now = new Timestamp(System.currentTimeMillis());
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setTimestamp(1, now);
            ps.setInt(2, id);
            ps.setInt(3, ownerId);
            ps.setTimestamp(4, now);
            return ps.executeUpdate() > 0;
        }
    }


    public boolean updateShareToken(int id, int ownerId, String token) throws SQLException {
        String sql = "UPDATE capsules SET share_token = ? WHERE id = ? AND owner_id = ? AND kind = 'capsule'";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (token == null) {
                ps.setNull(1, Types.VARCHAR);
            } else {
                ps.setString(1, token);
            }
            ps.setInt(2, id);
            ps.setInt(3, ownerId);
            return ps.executeUpdate() > 0;
        }
    }

    public CapsuleDTO findByToken(String token) throws SQLException {
        String sql = "SELECT " + CAPSULE_COLUMNS + " FROM capsules WHERE share_token = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, token);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapCapsule(rs);
                }
            }
        }
        return null;
    }

    public List<CapsuleDTO> findByMember(int userId) throws SQLException {
        String sql = JOIN_SELECT
                + " FROM capsules k JOIN users u ON u.id = k.owner_id"
                + " WHERE k.kind = 'capsule' AND ("
                + "   EXISTS (SELECT 1 FROM capsule_members m WHERE m.capsule_id = k.id AND m.user_id = ?)"
                + "   OR (k.owner_id = ? AND EXISTS (SELECT 1 FROM capsule_members m2 WHERE m2.capsule_id = k.id))"
                + " ) ORDER BY k.created_at DESC, k.id DESC";
        return queryJoined(sql, userId, userId);
    }

    public List<CapsuleDTO> findReceived(int userId) throws SQLException {
        String sql = JOIN_SELECT
                + " FROM capsule_recipients r JOIN capsules k ON k.id = r.capsule_id"
                + " JOIN users u ON u.id = k.owner_id"
                + " WHERE r.user_id = ? AND k.kind = 'capsule' AND k.share_token IS NOT NULL"
                + " ORDER BY k.created_at DESC, k.id DESC";
        return queryJoined(sql, userId);
    }

    private List<CapsuleDTO> queryJoined(String sql, int... ids) throws SQLException {
        List<CapsuleDTO> list = new ArrayList<CapsuleDTO>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < ids.length; i++) {
                ps.setInt(i + 1, ids[i]);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    CapsuleDTO c = mapCapsule(rs);
                    c.setOwnerNickname(rs.getString("owner_nickname"));
                    list.add(c);
                }
            }
        }
        return list;
    }

    private void insertFiles(Connection conn, int capsuleId, List<CapsuleFileDTO> files) throws SQLException {
        if (files == null || files.isEmpty()) {
            return;
        }
        String fileSql = "INSERT INTO capsule_files (capsule_id, original_name, saved_name, file_size) VALUES (?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(fileSql)) {
            for (CapsuleFileDTO f : files) {
                ps.setInt(1, capsuleId);
                ps.setString(2, f.getOriginalName());
                ps.setString(3, f.getSavedName());
                ps.setLong(4, f.getFileSize());
                ps.addBatch();
            }
            ps.executeBatch();
        }
    }

    private void rollbackQuietly(Connection conn) {
        if (conn != null) {
            try {
                conn.rollback();
            } catch (SQLException ignore) {
            }
        }
    }

    private void closeQuietly(Connection conn) {
        if (conn != null) {
            try {
                conn.setAutoCommit(true);
                conn.close();
            } catch (SQLException ignore) {
            }
        }
    }

    private CapsuleDTO mapCapsule(ResultSet rs) throws SQLException {
        CapsuleDTO c = new CapsuleDTO();
        c.setId(rs.getInt("id"));
        c.setOwnerId(rs.getInt("owner_id"));
        c.setKind(rs.getString("kind"));
        c.setTitle(rs.getString("title"));
        c.setContent(rs.getString("content"));
        c.setOpenAt(rs.getTimestamp("open_at"));
        c.setOpenedAt(rs.getTimestamp("opened_at"));
        c.setCreatedAt(rs.getTimestamp("created_at"));
        c.setShareToken(rs.getString("share_token"));
        return c;
    }

    private CapsuleFileDTO mapFile(ResultSet rs) throws SQLException {
        CapsuleFileDTO f = new CapsuleFileDTO();
        f.setId(rs.getInt("id"));
        f.setCapsuleId(rs.getInt("capsule_id"));
        f.setOriginalName(rs.getString("original_name"));
        f.setSavedName(rs.getString("saved_name"));
        f.setFileSize(rs.getLong("file_size"));
        return f;
    }
}
