
import os

import pandas as pd
import streamlit as st

from sqlalchemy import create_engine, text


# ====================================
# 1. PAGE CONFIGURATION
# ====================================

st.set_page_config(
    page_title="FastAPI Analytics",
    page_icon="📊",
    layout="wide",
)

st.title("FastAPI User Management")
st.subheader("Analytics Dashboard")


# ====================================
# 2. DATABASE CONNECTION
# ====================================

@st.cache_resource
def get_engine():

    database_url = os.getenv("DATABASE_URL")

    if not database_url:
        raise ValueError("DATABASE_URL not found")

    engine = create_engine(
        database_url,
        pool_pre_ping=True,
    )

    return engine


# ====================================
# 3. LOAD KPI DATA
# ====================================

@st.cache_data(ttl=60)
def load_kpi():

    engine = get_engine()

    with engine.connect() as connection:

        result = connection.execute(
            text("""
                SELECT
                    (
                        SELECT COUNT(*)
                        FROM v_analytics_users
                    ) AS total_users,

                    (
                        SELECT COUNT(*)
                        FROM v_analytics_posts
                    ) AS total_posts
            """)
        ).mappings().one()

    return result


# ====================================
# 4. LOAD POST STATUS
# ====================================

@st.cache_data(ttl=60)
def load_post_status():

    engine = get_engine()

    query = text("""
        SELECT
            status,
            COUNT(*) AS total_posts

        FROM v_analytics_posts

        GROUP BY status

        ORDER BY status
    """)

    with engine.connect() as connection:

        df = pd.read_sql_query(
            query,
            connection,
        )

    return df


# ====================================
# 5. DISPLAY DASHBOARD
# ====================================

try:

    engine = get_engine()

    with engine.connect() as connection:
        connection.execute(text("SELECT 1"))

    st.success("PostgreSQL connected successfully!")

    kpi = load_kpi()

    col1, col2 = st.columns(2)

    col1.metric(
        "Total Users",
        f"{kpi['total_users']:,}",
    )

    col2.metric(
        "Total Posts",
        f"{kpi['total_posts']:,}",
    )

    # =================================
    # 6. CHART
    # =================================

    st.subheader("Post Status Distribution")

    status_df = load_post_status()

    st.bar_chart(
        status_df.set_index("status")
    )

    # =================================
    # 7. DATA TABLE
    # =================================

    st.subheader("Post Status Details")

    st.dataframe(
        status_df,
        use_container_width=True,
        hide_index=True,
    )

except Exception as error:

    st.error(
        f"Dashboard error: {error}"
    )
