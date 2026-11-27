<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="dao.CapsuleDAO, dao.ShareDAO, dto.CapsuleDTO, dto.UserDTO" %>
<%
    String ctxPath = request.getContextPath();
    String token = request.getParameter("token");
    boolean tokenFormatOk = token != null && token.matches("[a-zA-Z0-9]{16,64}");

    UserDTO me = (UserDTO) session.getAttribute("loginUser");
    if (me == null && tokenFormatOk) {
        String back = ctxPath + "/shared.jsp?token=" + token;
        session.setAttribute("nextUrl", back);
        response.sendRedirect(ctxPath + "/login.jsp");
        return;
    }

    String sharedState = "invalid";
    if (me != null && tokenFormatOk) {
        CapsuleDTO sharedCap = new CapsuleDAO().findByToken(token);
        if (sharedCap != null) {
            String sharedRole = new ShareDAO().roleOf(sharedCap, me.getId());
            if ("none".equals(sharedRole)) {
                sharedState = "denied";
            } else {
                response.sendRedirect(ctxPath + "/view.jsp?id=" + sharedCap.getId());
                return;
            }
        }
    }
    pageContext.setAttribute("sharedState", sharedState);
%>
<%@ include file="header.jsp" %>
<c:choose>
    <c:when test="${sharedState == 'denied'}">
        <p class="error"><fmt:message key="shared.denied" /></p>
    </c:when>
    <c:otherwise>
        <p class="error"><fmt:message key="shared.invalid" /></p>
    </c:otherwise>
</c:choose>
<p><a href="<%= ctx %>/index.jsp" class="btn btn-back"><fmt:message key="write.home" /></a></p>
<%@ include file="footer.jsp" %>
