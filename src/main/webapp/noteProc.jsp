<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" errorPage="error.jsp"%>
<%@ page import="dao.CapsuleDAO, dao.ShareDAO, dto.CapsuleDTO, dto.UserDTO" %>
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

    CapsuleDTO target = new CapsuleDAO().findById(capsuleId);
    ShareDAO shareDao = new ShareDAO();
    String role = (target == null) ? "none" : shareDao.roleOf(target, me.getId());
    if (target == null || !"member".equals(role) || target.isOpenable()) {
        response.sendRedirect(ctxPath + "/list.jsp");
        return;
    }

    String note = request.getParameter("note");
    note = (note == null) ? "" : note.trim();
    if (note.length() <= 2000) {
        shareDao.saveNote(capsuleId, me.getId(), note);
        response.sendRedirect(ctxPath + "/view.jsp?id=" + capsuleId + "&noted=1");
    } else {
        response.sendRedirect(ctxPath + "/view.jsp?id=" + capsuleId);
    }
%>
