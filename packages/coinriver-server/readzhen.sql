if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[readzh]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[readzh]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS OFF 
GO


CREATE PROCEDURE readzh
	(
	@zh varchar(18),   --1
	@zjip varchar(20),  --2
	@bh int output,      --3
	@qydm varchar(50) output,  --4
	@djdm varchar(20) output,   --5
	@xm varchar(50) output,    --6
	@kl varchar(32) output,     --7
	@ye money output,           --8
	@khsj datetime output,     --9
	@yxx smallint output,        --10
	@zhdlsj datetime output,   --11
	@lb int output,                  --12
	@czjf int output,               --13
	@gjhy int output,              --14
	@firstday datetime output,   --15
	@lastday datetime output,   --16
	@js int output,                     --17
	@bybh varchar(30) output,  --18
	@xssc int output,                 --19
	@bygs int output,                --20
	@sjje money output,           --21
	@gblb smallint output,        --22
	@swqy varchar(20) output,  --23
	@jysj  datetime output,  --24
	@zjh  varchar(20) output,   --25
	@kssj datetime output,      --26
	@jssj datetime output,       --27
	@ljyfe money output,       --28
	@ljzse money output,       --29
	@yhkssj varchar(10) output,   --30
	@yhjssj varchar(10) output,    --31
	@yhfy money output,             --32
	@yh int output,                      --33
	@ptfy money output,             --34
	@bsfy money output,            --35
	@yhksjfsj datetime output,     --36 
	@dycdlsj datetime output,     --37
	@yhksqfy money output,        --38
	@zxzt int output,                     --39
	@lsjs int  output                      --40
	)
	AS
	if exists(select zh from zhxx where zh=@zh)
	   begin
		if exists(select * from fqip)
		   begin
			if exists(select * from fqip where ip=@zjip)
			    begin
				select @swqy=mc from fqip where ip=@zjip
				select @gblb=0
				select @bh=bh,@qydm=qydm,@djdm=djdm,@xm=xm,@kl=kl,@ye=ye,@khsj=khsj,@yxx=yxx,@zhdlsj=zhdlsj,@lb=lb,@czjf=czjf,@gjhy=gjhy,@firstday=firstday,@lastday=lastday,@js=js,@bybh=bybh,@xssc=xssc,@bygs=bygs,@sjje=sjje,@jysj=jysj,@zjh=zjh,@kssj=kssj,@jssj=jssj,@ljyfe=ljyfe,@ljzse=ljzse,@zxzt=zxzt from zhxx where zh=@zh
				if exists(select * from lszd where zh=@zh and zctc=0)
				   begin
					select @yhkssj=yhkssj,@yhjssj=yhjssj,@yhfy=yhfy,@yh=yh,@ptfy=ptfy,@bsfy=bsfy,@yhksjfsj=yhksjfsj,@dycdlsj=kssj,@yhksqfy=yhksqfy,@lsjs=js from lszd where zh=@zh and zctc=0
				   end
				else
				   begin
					select @yh=0
					select @yhfy=0
					select @ptfy=0
					select @bsfy=0
					select @yhksqfy=0
					select @dycdlsj=getdate()
					select @lsjs=0
				   end
			    end
			else
			    begin
				return -102    ---分区没有此机器
			    end
			
		   end
			
		else    ----没有添加区域
		   begin
			select @swqy='A'
			select @gblb=0
			select @bh=bh,@qydm=qydm,@djdm=djdm,@xm=xm,@kl=kl,@ye=ye,@khsj=khsj,@yxx=yxx,@zhdlsj=zhdlsj,@lb=lb,@czjf=czjf,@gjhy=gjhy,@firstday=firstday,@lastday=lastday,@js=js,@bybh=bybh,@xssc=xssc,@bygs=bygs,@sjje=sjje,@jysj=jysj,@zjh=zjh,@kssj=kssj,@jssj=jssj,@ljyfe=ljyfe,@ljzse=ljzse,@zxzt=zxzt from zhxx where zh=@zh
			if exists(select * from lszd where zh=@zh and zctc=0)
			   begin
				select @yhkssj=yhkssj,@yhjssj=yhjssj,@yhfy=yhfy,@yh=yh,@ptfy=ptfy,@bsfy=bsfy,@yhksjfsj=yhksjfsj,@dycdlsj=kssj,@yhksqfy=yhksqfy,@lsjs=js from lszd where zh=@zh and zctc=0
		                end
			else
			   begin
				select @yh=0
				select @yhfy=0
				select @ptfy=0
				select @bsfy=0
				select @yhksqfy=0
				select @dycdlsj=getdate()
				select @lsjs=0
			  end
		   end
	   end
	else
	   begin
		return -101     ---帐号不存在
	   end
	return 0

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

