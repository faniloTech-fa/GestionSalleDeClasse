function filterTable(inputId, tableSelector) {
    var input = document.getElementById(inputId);
    if (!input) return;
    var filter = input.value.toLowerCase();
    var table = document.querySelector(tableSelector);
    if (!table) return;
    var rows = table.getElementsByTagName('tr');
    for (var i = 1; i < rows.length; i++) {
        var row = rows[i];
        var text = row.textContent.toLowerCase();
        row.style.display = text.indexOf(filter) > -1 ? '' : 'none';
    }
}

function confirmFormToggle(checkbox) {
    if (!checkbox || checkbox.disabled) return false;
    if (checkbox.checked) {
        if (!confirm('Cochez pour libérer cette occupation. Une fois libérée, elle ne pourra plus être modifiée.')) {
            checkbox.checked = false;
            return false;
        }
    }
    return true;
}
