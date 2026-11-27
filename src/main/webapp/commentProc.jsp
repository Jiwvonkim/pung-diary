<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" errorPage="error.jsp"%>
<%@ page import="dao.CapsuleDAO, dao.InteractionDAO, dao.ShareDAO, dto.CapsuleDTO, dto.UserDTO" %>
<%
    UserDTO me = (UserDTO) session.getAttribute("loginUser");
    String ctxPath = request.getContextPath();
    if (me == null) {
        response.sendRedirect(ctxPath + "/login.jsp");
        return;
    }

    int capsuleId = 0;
    try {
        capsuleId = Integer.parseInt(request.getParameter("capsuleId"));
    } catch (NumberFormatException e) {
        capsuleId = 0;
    }

    if (!"POST".equals(request.getMethod()) || capsuleId <= 0) {
        response.sendRedirect(ctxPath + "/list.jsp");
        return;
    }

    CapsuleDTO target = new CapsuleDAO().findById(capsuleId);
    String role = (target == null) ? "none" : new ShareDAO().roleOf(target, me.getId());
    if (target == null || "none".equals(role) || target.isDiary() || !target.isOpenable()) {
        response.sendRedirect(ctxPath + "/list.jsp");
        return;
    }

    InteractionDAO dao = new InteractionDAO();
    String action = request.getParameter("action");
    String suffix = "";

    if ("add".equals(action)) {
        String content = request.getParameter("content");
        content = (content == null) ? "" : content.trim();
        if (content.length() < 1 || content.length() > 500) {
            suffix = "&cerr=1";
        } else {
            dao.addComment(capsuleId, me.getId(), content);
        }
    } else if ("delete".equals(action)) {
        int commentId = 0;
        try {
            commentId = Integer.parseInt(request.getParameter("commentId"));
        } catch (NumberFormatException e) {
            commentId = 0;
        }
        if (commentId > 0) {
            dao.deleteComment(commentId, capsuleId, me.getId(), "owner".equals(role));
        }
    }
    response.sendRedirect(ctxPath + "/view.jsp?id=" + capsuleId + suffix + "#comments");
%>
