package dto;

import java.sql.Timestamp;

public class UserDTO {
    private int id;
    private String username;
    private String password;
    private String nickname;
    private String lang = "ko";
    private Timestamp createdAt;

    public UserDTO() {
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getNickname() { return nickname; }
    public void setNickname(String nickname) { this.nickname = nickname; }

    public String getLang() { return lang; }
    public void setLang(String lang) { this.lang = lang; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
