/*
===============================================================================
SQL & 데이터베이스 통합 개인과제

Part 6. 윈도우 함수를 활용한 영업부서별 판매 상위 제품 분석
===============================================================================

[과제 개요 및 실무 시나리오]
부서별 제품 판매 실적과 순위, 판매 비중을 분석하여 주요 관리 제품을 파악합니다.

[과제 목표]
GROUP BY, DENSE_RANK, 윈도우 SUM 및 CTE 또는 서브쿼리 활용

[사용 환경]
- PostgreSQL, DBeaver

[데이터베이스 준비 안내]
Part 0 SQL을 실행하여 관계형 테이블을 준비하세요.
분석 기간: 2025-04-01 이상, 2025-07-01 미만
반품을 제외한 모든 판매 거래를 분석합니다. 결제 상태는 제한하지 않습니다.
할인 등이 반영된 sale_amount를 사용하며 기존 테이블을 수정하거나 삭제하지 않습니다.

[사용 데이터]
- 원본 파일: 제약회사_제품판매_데이터.csv
- 테이블: sales, products, product_groups, customers, sales_departments

[제출 결과물]
- 문제별 SQL 코드, 실행 결과 또는 화면 캡처
- 검증 결과 및 판단 근거, 필수 설명(주석)
- 기존 Part 1~3과 동일한 GitHub 저장소에 제출

[실행 전 확인]
Part 4를 먼저 완료하고 base_sales View가 존재하는지 확인하세요.
===============================================================================
*/
select * from base_sales
/* ============================================================================
문제 6-1. 윈도우 함수를 활용한 영업부서별 판매 상위 제품 분석
===============================================================================
[필수 요구사항]
1. base_sales View를 사용하세요.
2. GROUP BY로 영업부서별·제품별 판매금액 합계(product_sales)를 계산하세요.
3. DENSE_RANK()로 부서별 독립 순위(product_rank)를 계산하세요.
   판매금액 내림차순으로 순위를 부여하고 동점은 동일 순위로 처리하세요.
4. SUM() 윈도우 함수로 제품별 판매 비중을 계산하세요.
   product_sales_ratio = (부서별 제품 판매금액 / 부서 전체 판매금액) * 100
5. CTE 또는 서브쿼리로 순위 3위 이내 제품만 조회하세요. 공동 순위는 모두 포함하세요.
6. 다음 7개 컬럼을 출력하세요.
   sales_dept_id, sales_dept_name, product_id, product_name,
   product_sales, product_rank, product_sales_ratio
7. 판매 비중은 소수점 둘째 자리까지 표시하세요.
8. sales_dept_id, product_rank, product_id 순으로 모두 오름차순 정렬하세요.

[참고 SQL]
GROUP BY, SUM(), DENSE_RANK() OVER (...), PARTITION BY, WITH ... AS (...)
===============================================================================
*/

-- 6-1. 영업부서별 판매 상위 제품 분석 SQL 작성
with dept_sales_rank as(
select 
	sales_dept_id,
	sales_dept_name,
	product_id,
	product_name,
	sum(sale_amount) as product_sales,
	dense_rank() over(partition by sales_dept_name order by sum(sale_amount) desc) as product_rank,
	round(sum(sale_amount)*100.0 / sum(sum(sale_amount)) over(partition by sales_dept_name),2)  as product_sales_ratio
from base_sales
group by sales_dept_id,sales_dept_name,product_id,product_name
)
select
	sales_dept_id,
	sales_dept_name,
	product_id,
	product_name,
	product_sales,
	product_rank,
	product_sales_ratio
from dept_sales_rank
where product_rank<4
order by sales_dept_id asc,product_rank asc,product_id asc

-- 해석에 필요한 추가 확인 SQL 작성 (필요한 경우)
--부서별 상위 3개 제품의 빈도
with product_rank as(
SELECT *
FROM (
    SELECT 
        sales_dept_id,
        sales_dept_name,
        product_id,
        product_name,
        SUM(sale_amount) AS product_sales,
        DENSE_RANK() OVER (
            PARTITION BY sales_dept_id 
            ORDER BY SUM(sale_amount) DESC
        ) AS product_rank,
        ROUND(
            SUM(sale_amount) * 100.0 / SUM(SUM(sale_amount)) OVER (PARTITION BY sales_dept_id), 
            2
        ) AS product_sales_ratio
    FROM base_sales
    GROUP BY sales_dept_id, sales_dept_name, product_id, product_name
) sub
WHERE product_rank < 4
ORDER BY sales_dept_id ASC, product_rank ASC, product_id ASC
)
select product_name,count(*)
from product_rank
group by product_name
order by count(*) desc


--제품별 총판매량 정렬 + 총 판매 랭크 + 판매 개수 랭크
select
	product_name,
	sum(quantity) as quantity,
	sum(sale_amount) as sale_amount,
	sum(sale_amount)/sum(quantity) as price_per_product,
	dense_rank() over(order by sum(sale_amount) desc) as total_sale_rank,
	dense_rank() over(order by sum(quantity) desc) as quantity_rank,
	dense_rank() over(order by sum(sale_amount)/sum(quantity) desc) as ppp_rank
from base_sales
group by product_name
order by sale_amount desc

/* ============================================================================
[필수 설명 및 결과 해석]
1. 각 영업부서에서 판매금액이 가장 높은 제품을 제시하세요.
답변: 
수도권 병원1팀	:	인펙트주			3455625
수도권 병원2팀	:	프로바이오캡슐	2995655
영남영업팀		:	글루코밸런스정	6620504
호남영업팀		:	마크로신정		3307800
충청영업팀		:	인펙트주			4074000
강원영업팀		:	리피다운정 20mg	1887600
온라인사업팀		:	리피다운정 20mg	7622472

2. 여러 부서에서 높은 순위를 나타내는 동일 제품과 판매 특성을 설명하세요.
답변:
부서 별 상위 3개 제품들을 빈도수를 기반으로 정렬하면 리피다운정 20mg이 4번으로 가장 많은 빈도를 보였다.
리피다운정 20mg의 판매 특징은 30개 제품들 중 총 판매 가격과 총 판매 개수 모두 1위를 차지하였다.
개당 가격 평균을 나타내는 지표인 price_per_product의 등수도 7등으로 30개 제품중 상위권 랭크를 차지하고 있다.
이에 여러 부서에서 리피다운정 20mg이 높은 순위에 여러번 출현한 이유는 제품 자체의 종합 판매 순위가 매우 높기 때문이라고 생각할 수 있다.

3. 1위 제품 판매 비중이 가장 높은 부서를 확인하고 판매 집중도 관점에서 설명하세요.
답변: 
온라인 사업팀의 리피다운정 20mg 은 28.08로 다른 부서들의 1위 제품들과 비교 했을 때 가장 높은 비율을 차지한다.
이는 온라인 사업팀의 의약품 판매에 있어서 리피다운정 20mg에 판매 집중도가 높다고 볼 수 있다.

4. 판매금액이 높은 제품을 수익성이 높다고 판단할 수 있는지와 필요한 추가 데이터를 설명하세요.
답변:
판매 금액으로 수익성이 높음을 판단하려면 가격과 판매 개수 두가지의 측면으로 봐야한다고 생각한다.
앞서서 다룬 데이터 테이블의 단순 전체 판매금액으로 따지면 이 매출이 싼 가격에 많이 판건지, 판매 개수는 적지만 가격이 비싸서인지, 비싸면서도 많이 팔았는지 알 수 없기에 수익성이 좋은지 판단하기 어렵다.
수익성을 판단하기 위해선 판매 개수, 개당 가격과 더불어 추가로 해당 제품을 판매하며 남기는 이윤이 얼마인지의 데이터도 같이 고려해야 한다.

===============================================================================
*/

/*
[제출 전 확인]
[ ] 부서 및 제품 기준으로 집계했다.
[ ] 부서별 순위를 윈도우 함수로 계산하고 동점은 동일 순위로 처리했다.
[ ] 윈도우 함수 계산 후 3위 이내 제품을 추출했다.
[ ] 판매 비중의 분모는 상위 제품만이 아닌 부서 전체 판매금액이다.
[ ] 출력 컬럼, 반올림 및 정렬 조건을 충족했다.
[ ] 실제 지표를 근거로 해석하고 활용 조건과 한계를 설명했다.
[ ] 실행 결과 또는 화면 캡처와 SQL 파일을 GitHub에 제출했다.
*/
