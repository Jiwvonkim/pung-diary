<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" errorPage="error.jsp"%>
<%@ page import="dao.UserDAO, dto.UserDTO, util.PasswordUtil" %>
<%
    String username = request.getParameter("username");
    String password = request.getParameter("password");
    String saveId = request.getParameter("saveId");
    String errorKey = null;

    if (username == null || username.trim().isEmpty() || password == null || password.isEmpty()) {
        errorKey = "login.error.empty";
    } else {
        UserDTO found = new UserDAO().login(username.trim(), PasswordUtil.sha256(password));
        if (found != null) {
            session.setAttribute("loginUser", found);
            session.setMaxInactiveInterval(60 * 30);

            Object nextAttr = session.getAttribute("nextUrl");
            session.removeAttribute("nextUrl");
            String nextUrl = (nextAttr instanceof String) ? ((String) nextAttr).trim() : "";

            String ctxPath = request.getContextPath();
            Cookie c = new Cookie("savedId", found.getUsername());
            c.setPath(ctxPath.isEmpty() ? "/" : ctxPath);
            c.setMaxAge(saveId != null ? 60 * 60 * 24 * 7 : 0);
            response.addCookie(c);

            if (!nextUrl.isEmpty()) {
                response.sendRedirect(nextUrl);
            } else {
                response.sendRedirect(ctxPath + "/index.jsp");
            }
            return;
        }
        errorKey = "login.error.invalid";
    }
    request.setAttribute("errorKey", errorKey);
%>
<jsp:forward page="login.jsp" />