(async function() {
    const visitorCountElement = document.getElementById('visitorCount');

    if (!visitorCountElement) return;

    try {
        const response = await fetch("https://7b4bdsp250.execute-api.ap-south-1.amazonaws.com/count");
        const data = await response.json();
        visitorCountElement.textContent = data.count;
    } catch (error) {
        console.error("Error fetching visitor count:", error);
        visitorCountElement.textContent = "Error";
    }
})();