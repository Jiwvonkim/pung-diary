package dto;

import java.sql.Timestamp;

public class CommentDTO {

    private int id;
    private int capsuleId;
    private int userId;
    private String nickname;
    private String content;
    private Timestamp createdAt;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getCapsuleId() { return capsuleId; }
    public void setCapsuleId(int capsuleId) { this.capsuleId = capsuleId; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getNickname() { return nickname; }
    public void setNickname(String nickname) { this.nickname = nickname; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
