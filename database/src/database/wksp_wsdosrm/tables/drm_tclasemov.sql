create table wksp_wsdosrm.drm_tclasemov (
    clasemov_id          number default on null wksp_wsdosrm.drm_sclasemov.nextval not null enable,
    clasemov_clasemov    varchar2(40 char) not null enable,
    clasemov_eos         number(1, 0) not null enable,
    clasemov_descripcion varchar2(400 char),
    clasemov_activo      varchar2(1 char) default on null 'S' not null enable,
    created              date not null enable,
    created_by           varchar2(255 char) not null enable,
    updated              date not null enable,
    updated_by           varchar2(255 char) not null enable
);

alter table wksp_wsdosrm.drm_tclasemov
    add constraint drm_tclasemov_clasemov_activo_ck
        check ( clasemov_activo in ( 'S', 'N' ) ) enable;

alter table wksp_wsdosrm.drm_tclasemov
    add constraint drm_tclasemov_clasemov_clasemov_ck
        check ( clasemov_clasemov in ( 'CARGA', 'VENTA', 'SALIDA/ENTRADA - TRASLADO ENTRE SEDES', 'DONACIÓN', 'DEVOLUCIÓN',
                                       'ENTRADA - AJUSTE VARIOS', 'SALIDA - AJUSTE VARIOS' ) ) enable;

alter table wksp_wsdosrm.drm_tclasemov
    add constraint drm_tclasemov_clasemov_eos_ck
        check ( clasemov_eos in ( 1, 0, - 1 ) ) enable;

alter table wksp_wsdosrm.drm_tclasemov
    add constraint drm_tclasemov_clasemov_id_pk primary key ( clasemov_id )
        using index enable;


-- sqlcl_snapshot {"hash":"f151cd1bda753b95c5f720bcc659f7449374da21","type":"TABLE","name":"DRM_TCLASEMOV","schemaName":"WKSP_WSDOSRM","sxml":"\n  <TABLE xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TCLASEMOV</NAME>\n   <RELATIONAL_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>CLASEMOV_ID</NAME>\n            <DATATYPE>NUMBER</DATATYPE>\n            <DEFAULT_ON_NULL>\"WKSP_WSDOSRM\".\"DRM_SCLASEMOV\".\"NEXTVAL\"</DEFAULT_ON_NULL>\n            <NOT_NULL></NOT_NULL>\n            \n         </COL_LIST_ITEM>\n         <COL_LIST_ITEM>\n            <NAME>CLASEMOV_CLASEMOV</NAME>\n            <DATATYPE>VARCHAR2</DATATYPE>\n            <LENGTH>40</LENGTH>\n            <CHAR_SEMANTICS></CHAR_SEMANTICS>\n            <COLLATE_NAME>USING_NLS_COMP</COLLATE_NAME>\n            <NOT_NULL></NOT_NULL>\n            \n         </COL_LIST_ITEM>\n         <COL_LIST_ITEM>\n            <NAME>CLASEMOV_EOS</NAME>\n            <DATATYPE>NUMBER</DATATYPE>\n            <PRECISION>1</PRECISION>\n            <SCALE>0</SCALE>\n            <NOT_NULL></NOT_NULL>\n            \n         </COL_LIST_ITEM>\n         <COL_LIST_ITEM>\n            <NAME>CLASEMOV_DESCRIPCION</NAME>\n            <DATATYPE>VARCHAR2</DATATYPE>\n            <LENGTH>400</LENGTH>\n            <CHAR_SEMANTICS></CHAR_SEMANTICS>\n            <COLLATE_NAME>USING_NLS_COMP</COLLATE_NAME>\n            \n         </COL_LIST_ITEM>\n         <COL_LIST_ITEM>\n            <NAME>CLASEMOV_ACTIVO</NAME>\n            <DATATYPE>VARCHAR2</DATATYPE>\n            <LENGTH>1</LENGTH>\n            <CHAR_SEMANTICS></CHAR_SEMANTICS>\n            <COLLATE_NAME>USING_NLS_COMP</COLLATE_NAME>\n            <DEFAULT_ON_NULL>'S'</DEFAULT_ON_NULL>\n            <NOT_NULL></NOT_NULL>\n            \n         </COL_LIST_ITEM>\n         <COL_LIST_ITEM>\n            <NAME>CREATED</NAME>\n            <DATATYPE>DATE</DATATYPE>\n            <NOT_NULL></NOT_NULL>\n            \n         </COL_LIST_ITEM>\n         <COL_LIST_ITEM>\n            <NAME>CREATED_BY</NAME>\n            <DATATYPE>VARCHAR2</DATATYPE>\n            <LENGTH>255</LENGTH>\n            <CHAR_SEMANTICS></CHAR_SEMANTICS>\n            <COLLATE_NAME>USING_NLS_COMP</COLLATE_NAME>\n            <NOT_NULL></NOT_NULL>\n            \n         </COL_LIST_ITEM>\n         <COL_LIST_ITEM>\n            <NAME>UPDATED</NAME>\n            <DATATYPE>DATE</DATATYPE>\n            <NOT_NULL></NOT_NULL>\n            \n         </COL_LIST_ITEM>\n         <COL_LIST_ITEM>\n            <NAME>UPDATED_BY</NAME>\n            <DATATYPE>VARCHAR2</DATATYPE>\n            <LENGTH>255</LENGTH>\n            <CHAR_SEMANTICS></CHAR_SEMANTICS>\n            <COLLATE_NAME>USING_NLS_COMP</COLLATE_NAME>\n            <NOT_NULL></NOT_NULL>\n            \n         </COL_LIST_ITEM>\n      </COL_LIST>\n      <CHECK_CONSTRAINT_LIST>\n         <CHECK_CONSTRAINT_LIST_ITEM>\n            <NAME>DRM_TCLASEMOV_CLASEMOV_CLASEMOV_CK</NAME>\n            <CONDITION>clasemov_clasemov in ('CARGA','VENTA','SALIDA/ENTRADA - TRASLADO ENTRE SEDES','DONACI\u00d3N','DEVOLUCI\u00d3N','ENTRADA - AJUSTE VARIOS','SALIDA - AJUSTE VARIOS')</CONDITION>\n         </CHECK_CONSTRAINT_LIST_ITEM>\n         <CHECK_CONSTRAINT_LIST_ITEM>\n            <NAME>DRM_TCLASEMOV_CLASEMOV_EOS_CK</NAME>\n            <CONDITION>clasemov_eos in (1,0,-1)</CONDITION>\n         </CHECK_CONSTRAINT_LIST_ITEM>\n         <CHECK_CONSTRAINT_LIST_ITEM>\n            <NAME>DRM_TCLASEMOV_CLASEMOV_ACTIVO_CK</NAME>\n            <CONDITION>clasemov_activo in ('S','N')</CONDITION>\n         </CHECK_CONSTRAINT_LIST_ITEM>\n      </CHECK_CONSTRAINT_LIST>\n      <PRIMARY_KEY_CONSTRAINT_LIST>\n         <PRIMARY_KEY_CONSTRAINT_LIST_ITEM>\n            <NAME>DRM_TCLASEMOV_CLASEMOV_ID_PK</NAME>\n            <COL_LIST>\n               <COL_LIST_ITEM>\n                  <NAME>CLASEMOV_ID</NAME>\n               </COL_LIST_ITEM>\n            </COL_LIST>\n            <USING_INDEX></USING_INDEX>\n         </PRIMARY_KEY_CONSTRAINT_LIST_ITEM>\n      </PRIMARY_KEY_CONSTRAINT_LIST>\n      <DEFAULT_COLLATION>USING_NLS_COMP</DEFAULT_COLLATION>\n      <PHYSICAL_PROPERTIES>\n         <HEAP_TABLE></HEAP_TABLE>\n      </PHYSICAL_PROPERTIES>\n      \n   </RELATIONAL_TABLE>\n</TABLE>"}