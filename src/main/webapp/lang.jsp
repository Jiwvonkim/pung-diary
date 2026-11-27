<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" errorPage="error.jsp"%>
<%
    String lang = request.getParameter("lang");
    if (!"ko".equals(lang) && !"en".equals(lang)) {
        lang = "ko";
    }

    String ctxPath = request.getContextPath();
    Cookie c = new Cookie("lang", lang);
    c.setPath(ctxPath.isEmpty() ? "/" : ctxPath);
    c.setMaxAge(60 * 60 * 24 * 30);
    response.addCookie(c);

    String back = request.getHeader("Referer");
    if (back == null || back.isEmpty() || back.contains("Proc.jsp")) {
        back = ctxPath + "/index.jsp";
    }
    response.sendRedirect(back);
%>