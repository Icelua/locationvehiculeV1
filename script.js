// script.js
window.addEventListener('message', function(event) {
    const data = event.data;
    if (data.action === 'open') {
        document.getElementById('app').classList.remove('closed');
    } else if (data.action === 'close') {
        document.getElementById('app').classList.add('closed');
    }
});

document.addEventListener('DOMContentLoaded', function(){
    document.querySelectorAll('.rent-btn').forEach(btn => {
        btn.addEventListener('click', () => {
            const model = btn.getAttribute('data-model');
            const price = btn.getAttribute('data-price');
            fetch(`https://${GetParentResourceName()}/rentVehicle`, {
                method: 'POST',
                headers: {'Content-Type': 'application/json; charset=UTF-8'},
                body: JSON.stringify({ model: model, price: price })
            }).then(resp => resp.json()).then(resp => {
                // Server-side Lua répond via cb; rien à afficher ici, la logique se fait côté client
            });
        });
    });

    document.getElementById('closeBtn').addEventListener('click', () => {
        fetch(`https://${GetParentResourceName()}/close`, {
            method: 'POST',
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: JSON.stringify({})
        });
    });
});

// Callback handlers (FiveM NUI)
window.rentVehicleCallback = function(data) {
  // unused - we rely on server-side notify
};