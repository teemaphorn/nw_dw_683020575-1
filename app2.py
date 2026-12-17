import streamlit as st
import duckdb
import pandas as pd

st.set_page_config(page_title="คลังข้อมูล Northwind", layout="wide")

st.markdown("""
    <style>
    @media print {
        * {
            -webkit-print-color-adjust: exact !important;
            print-color-adjust: exact !important;
        }
    }
    .stApp {
        background: linear-gradient(135deg, #ECFEFF 0%, #CCFBF1 50%, #E0F2FE 100%);
        color: #0F172A;
    }
    .banner-box {
        background: linear-gradient(90deg, #0D9488 0%, #0284C7 100%);
        padding: 20px 28px;
        border-radius: 16px;
        color: white;
        margin-bottom: 16px;
        box-shadow: 0 4px 15px rgba(13, 148, 136, 0.25);
    }
    .banner-box h1 {
        color: white !important;
        margin: 0;
        font-size: 2rem;
    }
    .banner-box p {
        color: #CCFBF1 !important;
        margin: 6px 0 0 0;
        font-size: 1rem;
        font-weight: 500;
    }
    div[data-testid="stMetric"] {
        background-color: rgba(255, 255, 255, 0.9);
        border-left: 6px solid #14B8A6;
        padding: 15px 20px;
        border-radius: 12px;
        box-shadow: 0 2px 8px rgba(15, 118, 110, 0.08);
    }
    div[data-testid="stMetric"] label {
        color: #0F766E !important;
        font-weight: bold;
    }
    div[data-testid="stMetric"] div[data-testid="stMetricValue"] {
        color: #0369A1 !important;
    }
    </style>
""", unsafe_allow_html=True)

st.markdown("""
    <div class="banner-box">
        <h1>Hello world this is my first streamlit app:Miss Teemaphorn Hongkham Id:683020575-1</h1>
        <p>คลังข้อมูล Northwind</p>
    </div>
""", unsafe_allow_html=True)

con = duckdb.connect("northwind_dw.duckdb", read_only=True)

# ดึงข้อมูลทุกตารางและวิวทั้งหมดในคลังข้อมูล (ไม่กรองชื่อตารางทิ้ง)
raw_tables = con.execute("""
    select 
        schema_name as real_schema,
        table_name as "table",
        'BASE TABLE' as type,
        column_count as columns
    from duckdb_tables()
    where not internal
    union all
    select 
        schema_name as real_schema,
        view_name as "table",
        'VIEW' as type,
        column_count as columns
    from duckdb_views()
    where not internal
      and view_name not ilike 'q1%'
      and view_name not ilike 'q2%'
      and view_name not ilike 'q3%'
""").df()

def map_schema_label(row):
    s = str(row["real_schema"]).lower()
    t = str(row["table"]).lower()
    if "warehouse" in s or t.startswith("dim_") or t.startswith("fact_"):
        return "warehouse"
    elif "staging" in s or t.startswith("stg_"):
        return "staging"
    else:
        return "raw"

raw_tables["schema"] = raw_tables.apply(map_schema_label, axis=1)
raw_tables["sort_order"] = raw_tables["schema"].map({"raw": 1, "staging": 2, "warehouse": 3})
raw_tables = raw_tables.sort_values(["sort_order", "table"]).reset_index(drop=True)

row_counts = []
for _, row in raw_tables.iterrows():
    cnt = con.execute(f'select count(*) from "{row["real_schema"]}"."{row["table"]}"').fetchone()[0]
    row_counts.append(cnt)
raw_tables["rows"] = row_counts

tab1, tab2, tab3 = st.tabs(["1. ตารางในคลัง", "2. ดูข้อมูลในตาราง", "3. สรุปยอดขาย"])

with tab1:
    st.markdown("### :blue[ตารางในคลังข้อมูล]")
    raw_count = len(raw_tables[raw_tables["schema"] == "raw"])
    stg_count = len(raw_tables[raw_tables["schema"] == "staging"])
    wh_count = len(raw_tables[raw_tables["schema"] == "warehouse"])

    col1, col2, col3 = st.columns(3)
    col1.metric("schema raw", f"{raw_count} ตาราง")
    col2.metric("schema staging", f"{stg_count} ตาราง")
    col3.metric("schema warehouse", f"{wh_count} ตาราง")

    display_df = raw_tables[["schema", "table", "type", "rows", "columns"]]
    st.dataframe(display_df, width="stretch", hide_index=True, height=900)

with tab2:
    st.markdown("### :blue[ดูข้อมูลในตาราง]")
    if not raw_tables.empty:
        raw_tables["display_name"] = raw_tables["schema"] + "." + raw_tables["table"]
        selected = st.selectbox("เลือกตาราง:", raw_tables["display_name"].tolist())
        row_info = raw_tables[raw_tables["display_name"] == selected].iloc[0]
        df_data = con.execute(f'select * from "{row_info["real_schema"]}"."{row_info["table"]}"').df()
        st.dataframe(df_data, width="stretch")

with tab3:
    st.markdown("### :blue[สรุปยอดขาย]")
    try:
        sales_df = con.execute("""
            select 
                p.category_name as "หมวดหมู่สินค้า",
                round(sum(f.net_sales), 2) as "ยอดขายสุทธิ",
                count(distinct f.order_id) as "จำนวนออเดอร์"
            from main_warehouse.fact_sales f
            join main_warehouse.dim_product p on f.product_key = p.product_key
            group by 1
            order by 2 desc
        """).df()
        st.bar_chart(sales_df.set_index("หมวดหมู่สินค้า")["ยอดขายสุทธิ"], color="#0D9488")
        st.dataframe(sales_df, width="stretch", hide_index=True)
    except Exception:
        st.info("เลือกดูรายละเอียดได้จากแท็บ 1 และ 2")

con.close()