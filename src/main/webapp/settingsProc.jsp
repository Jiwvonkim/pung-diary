<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" errorPage="error.jsp"%>
<%@ page import="dao.ProfileDAO, dto.UserDTO" %>
<%
    UserDTO me = (UserDTO) session.getAttribute("loginUser");
    String ctxPath = request.getContextPath();
    if (me == null) {
        response.sendRedirect(ctxPath + "/login.jsp");
        return;
    }
    if (!"POST".equals(request.getMethod())) {
        response.sendRedirect(ctxPath + "/settings.jsp");
        return;
    }

    String nick = request.getParameter("nickname");
    nick = (nick == null) ? "" : nick.trim();
    if (nick.length() < 2 || nick.length() > 20) {
        response.sendRedirect(ctxPath + "/settings.jsp?err=nick");
        return;
    }

    new ProfileDAO().updateNickname(me.getId(), nick);
    me.setNickname(nick);
    session.setAttribute("loginUser", me);
    response.sendRedirect(ctxPath + "/settings.jsp?ok=saved");
%>
