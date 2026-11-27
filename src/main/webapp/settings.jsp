<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, dao.CapsuleDAO, dao.ProfileDAO, dto.CapsuleDTO, dto.ProfileDTO, dto.UserDTO" %>
<%
    UserDTO me = (UserDTO) session.getAttribute("loginUser");
    if (me == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>
<%@ include file="header.jsp" %>
<%
    ProfileDTO profile = new ProfileDAO().findByUserId(me.getId());
    int capsuleCount = 0;
    int diaryCount = 0;
    int openedCount = 0;
    for (CapsuleDTO entry : new CapsuleDAO().findByOwner(me.getId())) {
        if (entry.isDiary()) {
            diaryCount++;
        } else {
            capsuleCount++;
            if ("opened".equals(entry.getStatus())) {
                openedCount++;
            }
        }
    }
    String okParam = request.getParameter("ok");
    String errParam = request.getParameter("err");
    pageContext.setAttribute("profile", profile);
    pageContext.setAttribute("capsuleCount", capsuleCount);
    pageContext.setAttribute("diaryCount", diaryCount);
    pageContext.setAttribute("openedCount", openedCount);
    pageContext.setAttribute("saved", "saved".equals(okParam));
    pageContext.setAttribute("nickError", "nick".equals(errParam));
%>
<h2><fmt:message key="settings.title" /></h2>
<c:if test="${saved}"><p class="notice"><fmt:message key="settings.saved" /></p></c:if>
<c:if test="${nickError}"><p class="error"><fmt:message key="settings.err.nick" /></p></c:if>
<div class="settings-cols">
    <form action="<%= ctx %>/settingsProc.jsp" method="post" onsubmit="return checkNick(this);">
        <h3><fmt:message key="settings.profile" /></h3>
        <p class="hint"><fmt:message key="settings.username" /> : <c:out value="${profile.username}" /></p>
        <p class="hint"><fmt:message key="settings.joined" /> : <fmt:formatDate value="${profile.createdAt}" pattern="yyyy-MM-dd" /></p>
        <label><fmt:message key="settings.nickname" />
            <input type="text" name="nickname" maxlength="20" value="<c:out value='${profile.nickname}' />">
        </label>
        <p id="nickMsg" class="error"></p>
        <button type="submit"><fmt:message key="settings.save" /></button>
    </form>
    <div>
        <h3><fmt:message key="settings.stats" /></h3>
        <div class="stat-row">
            <div><b>${capsuleCount}</b><fmt:message key="settings.stat.capsule" /></div>
            <div><b>${openedCount}</b><fmt:message key="settings.stat.opened" /></div>
            <div><b>${diaryCount}</b><fmt:message key="settings.stat.diary" /></div>
        </div>
    </div>
</div>
<script>
function checkNick(f) {
    var v = f.nickname.value.trim();
    if (v.length < 2 || v.length > 20) {
        document.getElementById("nickMsg").textContent = "<fmt:message key='settings.js.nick' />";
        f.nickname.focus();
        return false;
    }
    return true;
}
</script>
<%@ include file="footer.jsp" %>
