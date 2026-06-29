def get_franchise_management_data(period: str = "month", start_date: str = "", end_date: str = ""):
    branches = [
        {
            "id": "chennai-adyar",
            "name": "Chennai Adyar",
            "manager": "Priya Raman",
            "students": 168,
            "trainers": 8,
            "monthly_revenue": 420000,
            "franchise_share": 117600,
            "curriculum_completion": 94,
            "certified_trainers": 7,
            "status": "Excellent",
        },
        {
            "id": "coimbatore-rs-puram",
            "name": "Coimbatore RS Puram",
            "manager": "Arun Kumar",
            "students": 142,
            "trainers": 6,
            "monthly_revenue": 336000,
            "franchise_share": 94080,
            "curriculum_completion": 89,
            "certified_trainers": 5,
            "status": "Good",
        },
        {
            "id": "madurai-kk-nagar",
            "name": "Madurai KK Nagar",
            "manager": "Nivetha S",
            "students": 96,
            "trainers": 5,
            "monthly_revenue": 214000,
            "franchise_share": 59920,
            "curriculum_completion": 81,
            "certified_trainers": 4,
            "status": "Watch",
        },
    ]

    total_revenue = sum(branch["monthly_revenue"] for branch in branches)
    total_share = sum(branch["franchise_share"] for branch in branches)
    total_trainers = sum(branch["trainers"] for branch in branches)
    certified_trainers = sum(branch["certified_trainers"] for branch in branches)
    average_completion = round(
        sum(branch["curriculum_completion"] for branch in branches) / len(branches)
    )

    return {
        "title": "Franchise Management",
        "subtitle": "Multi-branch control, revenue, curriculum, trainers, and leaderboard",
        "filter": {
            "period": period,
            "start_date": start_date,
            "end_date": end_date,
        },
        "overview": {
            "branches": 6,
            "active_students": 842,
            "monthly_revenue": "Rs 18.4L",
            "revenue_share": "28%",
        },
        "features": [
            {
                "title": "Multi-branch control",
                "detail": "Monitor active branches, students, trainers, and operations from one admin view.",
                "icon": "branches",
                "color": "blue",
            },
            {
                "title": "Revenue sharing",
                "detail": "Track gross revenue, franchise share, head office share, and pending settlement.",
                "icon": "revenue",
                "color": "green",
            },
            {
                "title": "Franchise analytics",
                "detail": "Compare branch growth, student retention, revenue, trainer quality, and compliance.",
                "icon": "analytics",
                "color": "purple",
            },
            {
                "title": "Standardized curriculum",
                "detail": "Push common course plans, lesson order, assignments, and assessment standards.",
                "icon": "curriculum",
                "color": "orange",
            },
            {
                "title": "Trainer certification",
                "detail": "Verify certified trainers, expiry dates, renewal status, and training completion.",
                "icon": "certificate",
                "color": "red",
            },
            {
                "title": "Branch leaderboard",
                "detail": "Rank branches by revenue, completion rate, student satisfaction, and compliance.",
                "icon": "leaderboard",
                "color": "blue",
            },
        ],
        "branches": branches,
        "charts": {
            "kpis": [
                {"label": "Gross Revenue", "value": total_revenue, "format": "money"},
                {"label": "Franchise Share", "value": total_share, "format": "money"},
                {"label": "Curriculum Avg", "value": average_completion, "format": "percent"},
                {
                    "label": "Certified Trainers",
                    "value": f"{certified_trainers}/{total_trainers}",
                    "format": "text",
                },
            ],
            "revenue_by_branch": [
                {
                    "label": branch["name"],
                    "value": branch["monthly_revenue"],
                    "share": branch["franchise_share"],
                }
                for branch in branches
            ],
            "revenue_share_split": [
                {"label": "Franchise Share", "value": total_share},
                {"label": "Head Office Share", "value": total_revenue - total_share},
            ],
            "trainer_certification": [
                {
                    "label": branch["name"],
                    "certified": branch["certified_trainers"],
                    "total": branch["trainers"],
                }
                for branch in branches
            ],
            "performance_scatter": [
                {
                    "label": branch["name"],
                    "students": branch["students"],
                    "revenue": branch["monthly_revenue"],
                    "completion": branch["curriculum_completion"],
                }
                for branch in branches
            ],
        },
        "leaderboard": [
            {"rank": 1, "branch": "Chennai Adyar", "score": 96, "badge": "Top Performer"},
            {"rank": 2, "branch": "Coimbatore RS Puram", "score": 90, "badge": "Fast Growth"},
            {"rank": 3, "branch": "Madurai KK Nagar", "score": 82, "badge": "Needs Support"},
        ],
    }
