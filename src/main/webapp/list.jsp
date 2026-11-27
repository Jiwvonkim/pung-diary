<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.ArrayList, java.util.List, dao.CapsuleDAO, dto.CapsuleDTO, dto.UserDTO" %>
<%
    UserDTO me = (UserDTO) session.getAttribute("loginUser");
    if (me == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>
<%@ include file="header.jsp" %>
<%
    String filterKind = request.getParameter("kind");
    if (!"capsule".equals(filterKind) && !"diary".equals(filterKind)
            && !"member".equals(filterKind) && !"received".equals(filterKind)) {
        filterKind = "all";
    }

    CapsuleDAO listDao = new CapsuleDAO();
    List<CapsuleDTO> capsules = new ArrayList<CapsuleDTO>();
    if ("member".equals(filterKind)) {
        capsules = listDao.findByMember(me.getId());
    } else if ("received".equals(filterKind)) {
        capsules = listDao.findReceived(me.getId());
    } else {
        for (CapsuleDTO entry : listDao.findByOwner(me.getId())) {
            if ("all".equals(filterKind) || filterKind.equals(entry.getKind())) {
                capsules.add(entry);
            }
        }
    }
    request.setAttribute("capsules", capsules);
    request.setAttribute("filterKind", filterKind);
%>
<h2><fmt:message key="list.title" /></h2>
<c:if test="${param.deleted == '1'}">
    <p class="notice"><fmt:message key="list.deleted" /></p>
    <script>
    window.onload = function () {
        alert("<fmt:message key='list.deleted' />");
    };
    </script>
</c:if>
<p><a href="<%= ctx %>/write.jsp" class="btn btn-main"><fmt:message key="nav.write" /></a></p>
<div class="filter-links">
    <a href="<%= ctx %>/list.jsp" class="${filterKind == 'all' ? 'active' : ''}"><fmt:message key="list.filter.all" /></a>
    <a href="<%= ctx %>/list.jsp?kind=capsule" class="${filterKind == 'capsule' ? 'active' : ''}"><fmt:message key="list.filter.capsule" /></a>
    <a href="<%= ctx %>/list.jsp?kind=diary" class="${filterKind == 'diary' ? 'active' : ''}"><fmt:message key="list.filter.diary" /></a>
    <a href="<%= ctx %>/list.jsp?kind=member" class="${filterKind == 'member' ? 'active' : ''}"><fmt:message key="list.filter.member" /></a>
    <a href="<%= ctx %>/list.jsp?kind=received" class="${filterKind == 'received' ? 'active' : ''}"><fmt:message key="list.filter.received" /></a>
</div>
<c:choose>
    <c:when test="${empty capsules}">
        <p><fmt:message key="list.empty" /></p>
    </c:when>
    <c:otherwise>
        <table class="capsule-table">
            <thead>
                <tr>
                    <th><fmt:message key="list.col.title" /></th>
                    <th><fmt:message key="list.col.kind" /></th>
                    <th><fmt:message key="list.col.openAt" /></th>
                    <th><fmt:message key="list.col.status" /></th>
                    <th><fmt:message key="list.col.remain" /></th>
                    <th></th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="cap" items="${capsules}">
                    <c:set var="mine" value="${cap.ownerId == sessionScope.loginUser.id}" />
                    <tr>
                        <td>
                            <c:choose>
                                <c:when test="${cap.status == 'diary'}"><img class="bottle-small" src="<%= ctx %>/img/pencil-s.png" alt=""></c:when>
                                <c:when test="${cap.status == 'opened'}"><img class="bottle-small" src="<%= ctx %>/img/cap-opened.png" alt=""></c:when>
                                <c:otherwise><img class="bottle-small" src="<%= ctx %>/img/cap-sealed.png" alt=""></c:otherwise>
                            </c:choose>
                            <c:out value="${cap.title}" />
                            <c:if test="${not mine}">
                                <br><span class="hint"><fmt:message key="list.from" /> : <c:out value="${cap.ownerNickname}" /></span>
                            </c:if>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${cap.diary}"><fmt:message key="list.kind.diary" /></c:when>
                                <c:otherwise><fmt:message key="list.kind.capsule" /></c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${cap.diary}"><fmt:formatDate value="${cap.createdAt}" pattern="yyyy-MM-dd HH:mm" /></c:when>
                                <c:otherwise><fmt:formatDate value="${cap.openAt}" pattern="yyyy-MM-dd HH:mm" /></c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${cap.status == 'sealed'}"><fmt:message key="list.status.sealed" /></c:when>
                                <c:when test="${cap.status == 'openable'}"><fmt:message key="list.status.openable" /></c:when>
                                <c:when test="${cap.status == 'opened'}"><fmt:message key="list.status.opened" /></c:when>
                                <c:otherwise><fmt:message key="list.status.diary" /></c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <c:if test="${cap.status == 'sealed'}">
                                <fmt:message key="list.remain">
                                    <fmt:param value="${cap.remainDays}" />
                                    <fmt:param value="${cap.remainHours}" />
                                    <fmt:param value="${cap.remainMinutes}" />
                                </fmt:message>
                            </c:if>
                        </td>
                        <td>
                            <a href="<%= ctx %>/view.jsp?id=${cap.id}" class="btn btn-view"><fmt:message key="list.view" /></a>
                            <c:if test="${mine}">
                                <c:if test="${cap.editable}">
                                    <a href="<%= ctx %>/edit.jsp?id=${cap.id}" class="btn btn-edit"><fmt:message key="list.edit" /></a>
                                </c:if>
                                <form action="<%= ctx %>/deleteProc.jsp" method="post" style="display:inline;" onsubmit="return confirmDelete();">
                                    <input type="hidden" name="id" value="${cap.id}">
                                    <button type="submit" class="btn btn-del"><fmt:message key="list.delete" /></button>
                                </form>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </c:otherwise>
</c:choose>
<div class="scene-foot">
    <jsp:include page="hero.jsp"><jsp:param name="bottle" value="off" /></jsp:include>
</div>
<script>
function confirmDelete() {
    return confirm("<fmt:message key='list.confirm.delete' />");
}
</script>
<%@ include file="footer.jsp" %>
