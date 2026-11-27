<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" errorPage="error.jsp"%>
<%@ page import="dao.UserDAO, util.PasswordUtil" %>
<jsp:useBean id="user" class="dto.UserDTO" scope="request" />
<jsp:setProperty name="user" property="username" param="username" />
<jsp:setProperty name="user" property="password" param="password" />
<jsp:setProperty name="user" property="nickname" param="nickname" />
<%
    String password2 = request.getParameter("password2");
    String username = user.getUsername();
    String rawPassword = user.getPassword();
    String nickname = user.getNickname();
    String errorKey = null;

    if (username == null || !username.matches("[a-zA-Z0-9]{4,20}")) {
        errorKey = "join.error.username";
    } else if (rawPassword == null || rawPassword.length() < 4 || rawPassword.length() > 20) {
        errorKey = "join.error.password";
    } else if (!rawPassword.equals(password2)) {
        errorKey = "join.error.password2";
    } else if (nickname == null || nickname.trim().length() < 2 || nickname.trim().length() > 20) {
        errorKey = "join.error.nickname";
    }

    if (errorKey == null) {
        UserDAO dao = new UserDAO();
        if (dao.existsByUsername(username)) {
            errorKey = "join.error.duplicate";
        } else {
            user.setPassword(PasswordUtil.sha256(rawPassword));
            user.setNickname(nickname.trim());
            dao.insert(user);
            response.sendRedirect(request.getContextPath() + "/login.jsp?joined=1");
            return;
        }
    }
    request.setAttribute("errorKey", errorKey);
%>
<jsp:forward page="join.jsp">
    <jsp:param name="from" value="proc" />
</jsp:forward>