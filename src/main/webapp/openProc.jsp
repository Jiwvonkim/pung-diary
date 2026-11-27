<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" errorPage="error.jsp"%>
<%@ page import="dao.CapsuleDAO, dto.UserDTO" %>
<%
    UserDTO me = (UserDTO) session.getAttribute("loginUser");
    String ctxPath = request.getContextPath();
    if (me == null) {
        response.sendRedirect(ctxPath + "/login.jsp");
        return;
    }

    int capsuleId = 0;
    try {
        capsuleId = Integer.parseInt(request.getParameter("id"));
    } catch (NumberFormatException e) {
        capsuleId = 0;
    }

    if (!"POST".equals(request.getMethod()) || capsuleId <= 0) {
        response.sendRedirect(ctxPath + "/list.jsp");
        return;
    }

    boolean opened = new CapsuleDAO().markOpened(capsuleId, me.getId());
    response.sendRedirect(ctxPath + "/view.jsp?id=" + capsuleId + (opened ? "&boom=1" : ""));
%>
